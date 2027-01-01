# ai.vrisama.in

The live copy is served from the `AI-Readiness-360` repo. Copy this folder there after a change.

Career test (₹99: interview and full report) and mock interview (₹29), in English, Kannada and Hindi.

- Page: this folder, a static site with no build step.
- Backend: `supabase/functions/interview` (deploy with JWT verification off; it checks the sign-in itself).
- Database: the `supabase/migrations/20261231*` and `2027010*` files.
- Quick questions with options (`interview_options`) are kept only in the database, because this repo is public. They come in sets of ten (`form`); a repeat test uses a set the person has not seen. Cloud and Data have two sets per level, the other 10 fields have one. A field gets the full test by itself once it has 10 basic and 10 senior questions (view `interview_full`). Manager questions and topics added after 1 January 2027 are also only in the database.
- Question audio: public storage bucket `interview-audio`, one `<question id>.mp3` each. English only so far; Kannada and Hindi questions are written live.
- Secrets in Supabase: `AICREDITS_API_KEY` (or `ANTHROPIC_API_KEY`), `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`. Optional: `INTERVIEW_ORIGINS`, `INTERVIEW_MODEL`, `INTERVIEW_REPORT_MODEL`.
- Scoring: each spoken answer gets 0 to 2 points on five checks (`CHECKS`), and the server adds them up. Raise `RUBRIC` when the scoring changes, so old and new scores are not compared.
- Prices: `PRICES` at the top of the function.
- Supabase Auth: add the site address to the allowed redirect URLs.
