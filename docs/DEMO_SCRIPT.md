# Five-minute demo

**Before**: do the README setup, install a debug build, create an account, set
the plan to **Pro** (the demo data exceeds the Free limit), seed the demo data
in Settings > Developer, and run the agent once so that a cached answer exists.
As a backup, use a build with `--dart-define=AI_MODE=fake`.

| Time | Show | Say |
|---|---|---|
| 0:00 | Login, then Dashboard | Student societies lose sponsors because follow-ups live in chats. Rabta shows who needs attention today. |
| 0:30 | Pipeline: drag a card from To contact to Contacted, then try an illegal column | Each stage is a class (State pattern) that knows its legal moves. |
| 1:10 | Partner: log a reply | The next date comes from a Strategy: 3, 2 or 1 days. |
| 1:35 | Follow-ups > Draft follow-ups | This is agentic AI: Gemini calls our Dart functions to find due partners and read their history, then ranks and drafts. |
| 2:20 | Edit a draft, Approve and open, Mark as sent | The person always approves. Nothing is sent automatically. |
| 2:50 | Read reply: paste "Yes, we can sponsor lunch for 100 people. Please send the MOU." | AI returns checked JSON: a summary, stage and next step. We confirm it. |
| 3:20 | New MOU, Preview PDF | Template Method fixes the layout, and a Factory picks the version for this partner type. |
| 3:50 | Airplane mode, regenerate a draft | A typed error and the cached answer, not a crash. |
| 4:15 | Plans | The business model: Free, Pro Rs 1,500, Team Rs 4,000. Payment is simulated. |
| 4:35 | `docs/TEST_REPORT.md` and `git show 07fbbb9` | Seven kinds of tests, and the refactor from a switch to the State pattern. |

**Likely questions**

- *Where is the API key?* Not in the app. Firebase AI Logic calls Gemini for us,
  and App Check verifies the app.
- *Can another user see my partners?* No. The rules allow only `users/{your id}`,
  and we test this on the Firebase emulator.
- *Can a partner's reply trick the AI?* The agent's tools only read data, replies
  are marked as untrusted, output is validated, and a person confirms changes.
- *Could a user bypass the plan limit?* Yes, with a modified app. Real billing
  would need server checks. It is out of scope here.
