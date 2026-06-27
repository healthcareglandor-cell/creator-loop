# CreatorLoop

CreatorLoop is an MVP Flutter web app for AI-powered creator discovery, peer feedback, niche matching, and internal exposure credits.

The product is intentionally not a views exchange. It does not promise YouTube views, subscribers, watch time, ranking, or growth. YouTube links are embedded with iframes, and CreatorLoop tracks only in-app engagement for internal ranking and feedback workflows.

## Stack

- Frontend: Flutter web
- Backend/Auth/Database: Convex
- Storage: optional Convex storage for profile images
- Video delivery: YouTube embed iframe only

The original brief also mentioned React and Supabase SQL/RLS. This project follows the explicit Flutter + Convex stack, while `supabase/schema.sql` is included as an optional reference artifact for the requested SQL/RLS deliverable.

## App Pages

- `/login`
- `/onboarding`
- `/feed`
- `/submit`
- `/dashboard`
- `/creator-hub`
- `/creator-hub/create`
- `/creator-hub/my-requests`
- `/creator-hub/my-work`
- `/creator-hub/disputes`
- `/creator-hub/profile`
- `/profile`
- `/admin`

## MVP Features

- Sign up/login UI and creator profile fields
- Submit YouTube video or Shorts links
- Required video duration field for calculating in-app watch thresholds
- YouTube URL validation and video ID extraction
- Duplicate prevention per creator/video
- Swipe-style discovery feed that excludes the current user's own videos
- Feed ranking by niche, language, trust, random tie-breaker, and in-app boost credits
- YouTube iframe embeds
- In-app engagement timer with page visibility and card focus checks
- Dynamic watch thresholds: under 60s requires 75%, 1-3m requires 60%, 3-10m requires 50%, over 10m requires 5 minutes
- One reward per user per video
- Daily watch reward and submit limits
- Feedback ratings and short text feedback
- Low-effort feedback detection before awarding feedback credits
- Report spam flow and admin moderation
- Dashboard metrics for videos, engagement, ratings, credits, and boosts

## Creator Hub Marketplace

Creator Hub turns CreatorLoop into a creator-to-creator service marketplace while keeping the product positioned around creator improvement, not fake views or engagement exchange.

Creators can create requests for:

- Thumbnail help
- Title improvement
- Hook review
- Script review
- Video editing
- Collaboration

Each request includes type, optional linked video, title, description, niche, language, budget type, budget amount, deadline, requirements, and lifecycle status.

Lifecycle:

1. Request owner creates a request.
2. Credit-based jobs lock the request budget in escrow immediately.
3. Other creators apply with a message, portfolio links, and expected delivery time.
4. Request owner accepts one application.
5. Accepted helper submits work.
6. Owner approves, reviews, and completes the request.
7. Credit escrow is released to the helper after approval.
8. Either side can open a dispute for admin review.

Cash jobs are MVP-only external arrangements. CreatorLoop displays a warning that cash payments are handled outside CreatorLoop and does not process payments or withdrawals.

Creator Hub reputation tracks jobs completed, average rating, on-time delivery, revision rate, dispute count, and portfolio readiness. Notifications are created for key events such as new applications, accepted applications, submitted work, completed requests, disputes, and credit release.

Convex tables:

- `hubRequests`
- `hubApplications`
- `hubSubmissions`
- `hubReviews`
- `hubEscrowTransactions`
- `hubDisputes`
- `notifications`

## Run Frontend

```bash
flutter pub get
flutter run -d chrome --dart-define=CONVEX_URL=https://fastidious-salmon-946.convex.cloud
```

For a production web build:

```bash
flutter build web --dart-define=CONVEX_URL=https://fastidious-salmon-946.convex.cloud
```

## Convex Setup

Install the backend tooling:

```bash
npm install
npm run convex:dev
```

To deploy these functions to the live backend, configure Convex credentials first:

```bash
export CONVEX_DEPLOYMENT=<your-deployment-kind-and-name>
# or set CONVEX_DEPLOY_KEY in CI/terminal if you use deploy keys
npx convex deploy
```

The Flutter app is already pointed at:

```text
https://fastidious-salmon-946.convex.cloud
```

The Convex schema and functions live in `convex/`:

- `app.ts`: public HTTP API used by the Flutter web app
- `schema.ts`: profiles, videos, watch_history, feedback, credit_transactions, reports, boosts
- `profiles.ts`: authenticated profile onboarding and daily limit helpers
- `videos.ts`: submit, duplicate validation, boost spending, moderation
- `feed.ts`: discovery feed and in-app engagement rewards
- `feedback.ts`: feedback creation, meaningful feedback reward, reports
- `admin.ts`: moderation queues and suspicious users

Seed data is available at `seed/creatorloop_seed.json`. Import it manually through the Convex dashboard or adapt it into a one-off seed mutation after your Convex deployment is initialized.

## Policy-Safe Positioning

Use copy like:

- Get feedback
- Discover creators
- Earn exposure credits
- Boost inside CreatorLoop
- In-app engagement

Avoid copy like:

- Get guaranteed YouTube views
- Exchange views
- Buy views
- Watch to increase YouTube metrics
- Sub4Sub

## Anti-Cheat Notes

The Flutter demo implements client-side timer checks for MVP UX, but trusted enforcement belongs on the Convex server. The included Convex mutations enforce the important constraints:

- No rewards on a creator's own video
- One rewarded watch per user/video
- Daily watch reward limit
- Daily submit limit
- Server-calculated watch threshold from submitted duration
- Required page-visible and card-focused signals
- Suspicious watch history flags
- Meaningful feedback gate before +2 credits
- Reports and auto-pause thresholds
- Low trust or suspicious users can be lowered in feed priority

These protections track only CreatorLoop activity. They should not be represented as YouTube analytics or official YouTube view tracking.
