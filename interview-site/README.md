# ai.vrisama.in

The live copy is served from the `AI-Readiness-360` repo. Copy this folder there after a change.

Career test (₹99: interview and full report) and mock interview (₹29), in English, Kannada and Hindi.

- Page: this folder, a static site with no build step.
- Backend: `supabase/functions/interview` (deploy with JWT verification off; it checks the sign-in itself).
- Database: the `supabase/migrations/20261231*` and `20270101*` files.
- Quick questions with options (`interview_options`) are kept only in the database, because this repo is public. All 12 fields have 20. A field gets the full test by itself once it has 10 basic and 10 senior questions (view `interview_full`). Manager questions and topics added after 1 January 2027 are also only in the database.
- Question audio: public storage bucket `interview-audio`, one `<question id>.mp3` each. English only so far; Kannada and Hindi questions are written live.
- Secrets in Supabase: `AICREDITS_API_KEY` (or `ANTHROPIC_API_KEY`), `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`. Optional: `INTERVIEW_ORIGINS`, `INTERVIEW_MODEL`, `INTERVIEW_REPORT_MODEL`.
- Prices: `PRICES` at the top of the function.
- Supabase Auth: add the site address to the allowed redirect URLs.
