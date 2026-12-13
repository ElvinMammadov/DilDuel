# DilDuel Roadmap: Retention and Engagement

Goal: give users a reason to open the app every day and to keep improving.

Status legend: `[ ]` not started, `[~]` in progress, `[x]` done.

## Starting point

- **Has:** quiz, listening, training by topic and level, bookmarks, search,
  results history, Firestore sync, accounts with a guest mode, animated result
  screens (`ResultAnimation`, Lottie).
- **Underused data:** every answer is stored (`AnswerRecord`), plus training
  progress and results. This is enough for personalised review without new
  infrastructure.
- **Missing:** notifications, streaks, daily goals, achievements, sharing, and
  analytics (only `firebase_core`, auth and Firestore are installed).

## Phase 0: Measure first

- [x] Add `firebase_analytics` (`lib/core/analytics/analytics_service.dart`).
- [x] Log events: `quiz_started`, `quiz_completed`, `listening_started`,
      `listening_completed`, `training_opened`, `bookmark_added`,
      `word_searched`, `login`, `sign_up`. User properties: `auth_state`,
      `app_language`.
- [x] Consent Mode: measurement denied by default (manifest and Info.plist),
      granted only after the ad consent flow allows it (`AdsCubit`).
- [ ] Day-1 and day-7 return: no code needed, read it from the Retention report
      once real data has come in.
- [ ] Mention analytics in the privacy policy (`docs/privacy`, az and de).

Without this, every later feature is a guess.

**Counting users (proposed decision):** use Analytics, not a self-made guest ID
in Firestore. A custom ID needs unauthenticated Firestore writes (fake IDs,
cost per install, overcounting on reinstall) and rebuilds what Analytics gives
for free (realtime users, DAU/WAU/MAU, retention). Connect Analytics to the
existing ad consent flow (`ad_consent.dart`) so EU users who decline are not
tracked, and mention it in the privacy policy.

**Guest data in the cloud (later):** if guest progress should survive a
reinstall, use Firebase Anonymous Auth, not a custom ID. The existing rules
keep working, and `linkWithCredential` upgrades the guest to a real account
under the same `uid`, which would replace the keep/discard dialog. It needs
`currentUser != null` checks (e.g. `_isSignedIn` in the sync repositories) to
distinguish anonymous from real users, and abandoned anonymous accounts need
cleanup. Revisit when streaks and achievements need guest data to sync.

## Phase 1: Build the daily habit (biggest impact)

- [ ] **Daily goal and streak.** For example "10 words or 1 test per day", with
      a flame counter on Home.
- [ ] **Daily reminder.** `flutter_local_notifications` at a time the user
      picks, e.g. "Your 5-day streak ends tonight". Ask for permission after
      the first completed test, not at install.
- [ ] **Word of the day** on Home, reusable as the notification text.
- [ ] **Next step after a result.** Add "Review mistakes" and "Continue
      training" next to "Try again" on `QuizResultView` and
      `ListeningResultView`.

## Phase 2: Make learning work better

- [ ] **Review mistakes.** A quick round of only the words answered wrong.
- [ ] **Smart review (spaced repetition).** A "Words to review" test built from
      `AnswerRecord`, weighting wrong and old words higher.
- [ ] **Bookmarks as flashcards.** A practice mode instead of just a list.

## Phase 3: Reward and share

- [ ] **Achievements and levels.** Badges such as "First test", "7-day streak",
      "100 words learned", plus XP toward levels.
- [ ] **Share your result.** A card with score and the trophy or stars from the
      result animations, via `share_plus`.
- [ ] **In-app review prompt** (`in_app_review`), only after a 90%+ result.

## Phase 4: Social and reach

- [ ] **Friend duels.** Send a friend a 10-word challenge link and compare
      scores (needs accounts and Firestore; the largest feature).
- [ ] **Home-screen widget** with the word of the day.
- [ ] **Weekly progress summary** (notification or email): words learned,
      accuracy, streak.

## Suggested first sprint

Phase 0, plus streak, daily reminder and next-step buttons from Phase 1
(about a week). It uses data already stored and tests whether a daily habit
brings users back.

## Watch-outs

- **Notifications:** at most one per day. Spammy ones cause uninstalls.
- **Guest users:** streaks and achievements need to sync, so the guest data
  dialog should nudge guests to create an account.
- **Ads:** do not show an ad right when a streak or achievement is celebrated.
