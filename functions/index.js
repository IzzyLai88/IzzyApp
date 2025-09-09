/* eslint-disable max-len */
/* eslint-disable require-jsdoc */
const {onRequest} = require("firebase-functions/v2/https");
const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore, FieldValue} = require("firebase-admin/firestore");
const corsHandler = require("cors")({origin: true});
const OpenAI = require("openai");

initializeApp();

async function callOpenAIWithRetry(client, payload, retries = 2) {
  let delay = 600;
  for (let i = 0; i <= retries; i++) {
    try {
      return await client.responses.create(payload);
    } catch (err) {
      const code = (err && err.status) || (err && err.code) || 500;
      if ((code === 429 || code === 500 || code === 503) && i < retries) {
        await new Promise((r) => setTimeout(r, delay));
        delay *= 2;
        continue;
      }
      throw err;
    }
  }
}

exports.analyzeJournal = onRequest(
    {region: "us-central1", secrets: ["OPENAI_API_KEY"]},
    async (req, res) => {
      corsHandler(req, res, async () => {
        try {
          if (req.method !== "POST") {
            return res.status(405).send("Method not allowed");
          }

          const authHeader = req.headers.authorization || "";
          const token = authHeader.startsWith("Bearer ") ?
          authHeader.substring(7) :
          null;
          if (!token) return res.status(401).json({error: "Missing ID token"});

          const auth = getAuth();
          const decoded = await auth.verifyIdToken(token);
          const userId = decoded.uid;

          const {journalEntryId, journalText, moodType, selectedGenres} = req.body || {};
          if (!journalEntryId || !journalText) {
            return res.status(400).json({error: "journalEntryId and journalText are required"});
          }

          const client = new OpenAI({apiKey: process.env.OPENAI_API_KEY});

          const ALLOWED_MOODS = [
            "happy", "sad", "calm", "stressed", "excited", "angry",
            "lonely", "anxious", "grateful", "tired", "confused",
          ];

          const jsonSchema = {
            type: "object",
            additionalProperties: false,
            properties: {
              mood: {
                type: "object",
                additionalProperties: false,
                properties: {
                  detected_mood: {type: "string", enum: ALLOWED_MOODS},
                  summary: {type: "string"},
                },
                required: ["detected_mood", "summary"],
              },
              playlist: {
                type: "object",
                additionalProperties: false,
                properties: {
                  title: {type: "string"},
                  description: {type: "string"},
                  genres: {
                    type: "array",
                    items: {type: "string"},
                    minItems: 3,
                    maxItems: 6,
                  },
                  songs: {
                    type: "array",
                    minItems: 8,
                    maxItems: 15,
                    items: {
                      type: "object",
                      additionalProperties: false,
                      properties: {
                        title: {type: "string"},
                        artist: {type: "string"},
                      },
                      required: ["title", "artist"],
                    },
                  },
                },
                required: ["title", "description", "genres", "songs"],
              },
            },
            required: ["mood", "playlist"],
          };

          const preferenceNote = moodType ?
          `Mood preference: ${moodType}.` :
          "No mood preference selected by user (Skip).";

          const genreNote =
          Array.isArray(selectedGenres) && selectedGenres.length ?
            `User selected genres: ${selectedGenres.join(", ")}. Prefer these.` :
            "User did not select genres. Choose appropriate ones.";

          const prompt = `
You analyze a private journal entry and produce strictly in JSON:

1) mood:
   - detected_mood: exactly ONE word and must be one of:
     [happy, sad, calm, stressed, excited, angry, lonely, anxious, grateful, tired, confused].
   - summary: 1–2 sentences summarizing the journal entry.

2) playlist:
   - title and description
   - 3–6 genres
   - 8–15 song suggestions (title & artist).

If moodType == "match": mirror the user's current mood with music.
If moodType == "uplift": move gently toward a brighter, supportive mood.
If user provided genres, prefer them; otherwise choose sensible ones.
Keep everything PG and broadly popular/streamable.

Return only the JSON object (no prose).

Journal:
"""${journalText}"""

${preferenceNote}
${genreNote}
`.trim();

          const payload = {
            model: "gpt-4.1-mini",
            input: prompt,
            text: {
              format: {
                type: "json_schema",
                name: "JournalMusicAnalysis",
                schema: jsonSchema,
                strict: true,
              },
            },
            max_output_tokens: 900,
          };

          const r = await callOpenAIWithRetry(client, payload);

          let jsonStr = "{}";
          if (r.output_text) {
            jsonStr = r.output_text;
          } else if (r.output && r.output[0] && r.output[0].content &&
                   r.output[0].content[0] && r.output[0].content[0].text) {
            jsonStr = r.output[0].content[0].text;
          }

          const parsed = JSON.parse(jsonStr);
          const mood = parsed.mood || {};
          const playlist = parsed.playlist || {};

          let detected = (mood.detected_mood || "").toString().trim().toLowerCase();
          if (!ALLOWED_MOODS.includes(detected)) {
            detected = "confused";
          }

          const db = getFirestore();
          const batch = db.batch();

          const moodRef = db.collection("moods").doc();
          batch.set(moodRef, {
            userId,
            journalEntryId,
            detectedMood: detected,
            summary: mood.summary || "",
            valence: mood.valence || null,
            arousal: mood.arousal || null,
            createdAt: FieldValue.serverTimestamp(),
          });

          const playlistRef = db.collection("playlists").doc();
          batch.set(playlistRef, {
            userId,
            journalEntryId,
            moodType: moodType || null,
            title: playlist.title || "",
            description: playlist.description || "",
            genres: Array.isArray(playlist.genres) ? playlist.genres : [],
            songs: Array.isArray(playlist.songs) ? playlist.songs : [],
            createdAt: FieldValue.serverTimestamp(),
          });

          await batch.commit();

          return res.json({
            ok: true,
            moodDocId: moodRef.id,
            playlistDocId: playlistRef.id,
            playlist,
          });
        } catch (e) {
          const status = (e && e.status) || 500;
          const msg = (e && e.message) || "Server error";
          console.error("analyzeJournal error:", status, msg, e);
          return res.status(status).json({error: msg});
        }
      });
    },
);
