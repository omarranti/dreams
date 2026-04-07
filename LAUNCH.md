# dream — Launch Playbook

> see it to free it.

A phased launch plan for the dream iOS app, built around the **ORB framework** (Owned / Rented / Borrowed) and a **5-phase rollout** that builds compounding momentum instead of betting everything on one moment.

This is a living document. Update it as decisions land and learnings come in.

---

## North Star

Don't optimize for a launch day spike. Optimize for the **first 10,000 daily-remembered dreams logged** and the **first 500 founding members** who feel like they're inside something.

The dream brand is calm, premium, and patient. The launch should feel the same: invite-only, low-noise, high-trust. No countdown timers screaming in red, no popup interrupters, no "limited time only — act now."

---

## Phase 1 — Internal (now → soft alpha)

**Goal:** Validate the core capture loop with people you can call.

- 10–15 hand-picked early users from your network (friends who already journal, sleep-trackers, therapists, mindfulness folks)
- Daily TestFlight build, weekly check-in
- Metrics that matter: *did they capture a dream within 24 hours of waking?* and *did they come back the next day?*
- Friction log: every screen they hesitated on becomes a candidate fix

**Asks of testers:**
- Capture for 7 days
- One 20-minute call at the end of the week
- A single line: "what would make you uninstall this?"

**Don't yet:** Marketing, social, public landing page traffic.

---

## Phase 2 — Alpha (waitlist live, no product yet)

**Goal:** Build a waitlist of ~500 high-intent people while you finish the app.

- Landing page goes live at `dream.app` (or wherever)
- Single CTA: **join the waitlist**
- No pricing visible yet — pricing reveal is a future launch moment of its own
- Add a counter to the page: *"X dreamers waiting"* (real, not fake)
- Soft-share to your personal network — Twitter, LinkedIn, group chats. **No paid ads.**
- Set up `hello@dream.app` for replies

**Owned channel setup (do this now, not later):**
- Email list (Buttondown or Loops — both have aesthetic templates that match the brand)
- Domain on a real provider with SPF/DKIM so your launch email doesn't go to spam
- A "field notes" blog at `/notes` for occasional long-form pieces about dreaming, jung, sleep science, the build process

**First essay topics (don't write them all — pick 2):**
- "why we're not going to interpret your dreams"
- "the case for a journal that forgets"
- "what jung knew that today's wellness apps don't"

---

## Phase 3 — Beta (controlled invitations from the waitlist)

**Goal:** Get 50–100 active beta users sending real feedback.

- TestFlight invitations sent in batches of 25 from the waitlist
- **Selection criteria:** people who replied to a confirmation email with an actual sentence, not just clicked. Self-selection = signal.
- "Beta" tag visible in the app's settings screen so users feel it
- One weekly "founders' update" email — what shipped, what's broken, what's next, signed by a real human

**Add to landing page during this phase:**
- A small founders' wall showing the first 100 members (initials or first names only, with permission)
- Three real testimonials (not generated, not embellished)
- Press kit page at `/press` (logo, screenshots, brand story, contact email)

---

## Phase 4 — Early Access (paid tiers go live)

**Goal:** First paying customers, validate willingness to pay before Product Hunt.

- Open the four pricing tiers (Wander free, Moonlight $4.99/mo, Nebula $39/yr, Twilight $129 lifetime)
- **Founders' Twilight discount:** first 100 lifetime buyers get $99 instead of $129. Surface this on the pricing card. Hard-cap it at 100 — actually enforce the cap. No fake scarcity.
- Founders also get: name on the founders' wall, a private Discord/Slack channel, early access to every future mode
- Open self-serve signup but throttle invites to ~50/week so the companion (which costs you per call) doesn't bleed budget

**Cap rationale:** Twilight at $129 sells well at small numbers, but only 100 founders should ever exist. After that the price stays $129 but the founders' perks are gone forever. This is a one-time thing — not an "early bird discount" that comes back every quarter.

---

## Phase 5 — Full launch (Product Hunt + press)

**Goal:** Big visible moment that converts borrowed attention into owned relationships.

### Product Hunt — the big one

**4 weeks before:**
- Pick a launch date (Tuesday or Wednesday — best traffic, lowest competition vs. Mondays/Fridays)
- Build relationships with 5–10 hunters/upvoters who actually use journaling apps (not blanket "please upvote my launch" DMs)
- Soft-engage in r/Dreams, r/Jung, r/journaling, /r/mindfulness — provide value, never link-drop your product
- Find 3 productivity/wellness creators on YouTube/TikTok and offer them lifetime Twilight access in exchange for an honest review (not paid placement — just access)

**2 weeks before:**
- Lock the listing copy:
  - **Tagline:** "see it to free it. a quiet dream journal with a companion that asks better questions."
  - **First comment** (yours, posted at 12:01am PT launch day): a personal story about why you built it. Not a feature dump.
  - **Gallery:** 4 screenshots + 1 30-second screen recording
- Email your beta users a heads-up: "we're launching on Product Hunt next Tuesday. if dream has been useful to you, a short comment about what changed would mean a lot. no pressure."

**Launch day (Tuesday, 12:01am PT):**
- Post goes live, you post the first comment yourself
- 6am: Email blast to the entire waitlist (~500–2000 people by now)
- 9am: Social posts (Twitter thread, LinkedIn post, IG carousel — not all the same copy)
- All day: Reply to every single comment within 30 minutes. Be human, not corporate.
- Don't spam the same people twice. One email, one post per platform.
- 6pm: Quick "thank you" mid-day post on Twitter showing where you're ranking
- 11pm: Final push to your network if rank is close

**After launch:**
- Day 2: Follow-up email to everyone who signed up — onboarding sequence kicks in
- Day 3: A "what we learned from launching" post on the blog (this gets shared more than the launch itself)
- Week 2: Reach out to every commenter who left a real reply with a personal thank-you

### Press

Pitch these journalists/publications **2 weeks before** the public launch (let them break the story first if they want):

- **TechCrunch** — Sarah Perez covers consumer iOS apps
- **The Verge** — Ashley Carman covers wellness/sleep tech
- **Wired** — Sara Harrison covers mental health tech
- **Lifehacker** — they cover indie productivity tools heavily
- **Sifted / The Information** — for the indie/founder angle

Your pitch is **not** "AI dream interpretation app" (everyone is doing that). Your pitch is: **"the anti-interpretation app — built around the idea that the meaning belongs to the dreamer, not the algorithm."** That's the headline.

---

## ORB Channel Plan

### Owned

| Channel | Status | Priority | Notes |
|---|---|---|---|
| Landing page (`dream.app`) | Live | ★★★ | Already token-aligned. Add launch elements (see below). |
| Waitlist email list | Pending | ★★★ | Pick provider this week. Recommend Loops or Buttondown. |
| `/notes` blog | Pending | ★★ | 2 essays before public launch. SEO bonus. |
| Founders' Discord/Slack | Pending | ★ | Don't open until Phase 4. Max 100 members. |

### Rented

| Channel | Status | Priority | Notes |
|---|---|---|---|
| Twitter/X | Pending | ★★ | Build in public. Show screenshots, ask questions. ~3 posts/week. |
| Reddit (r/Dreams, r/Jung, r/journaling) | Pending | ★★ | Provide value for 30 days before mentioning the app once. |
| TikTok | Optional | ★ | Only if you have someone who can make calm, slow content. Don't try to chase trends. |
| Product Hunt | Phase 5 | ★★★ | Target Tuesday launch, aim for top 5 of the day. |
| Hacker News (Show HN) | Phase 5 | ★ | Same week as PH. Title: "Show HN: dream — a journal that won't interpret your dreams" |

### Borrowed

| Opportunity | Effort | Notes |
|---|---|---|
| Podcast: *Tara Brach* | High | Aspirational. Reach out via her producer with a personal note. |
| Podcast: *On Being* (Krista Tippett) | High | Same. |
| Newsletter: *Maybe Baby* (Haley Nahman) | Medium | Audience match: introspective, lowercase, calm. |
| Newsletter: *The Ann Friedman Weekly* | Medium | Strong match. |
| YouTube: indie productivity reviewers (Matt D'Avella, Cal Newport-adjacent) | Medium | Send a TestFlight invite + handwritten note. |
| Instagram: jungian psychology accounts | Low | DM 5–10 mid-tier accounts. Offer lifetime access for an honest take. |

---

## Landing page additions for launch

These get added to `index.html` — separate from the core marketing page so they can be removed/swapped after launch.

1. **Waitlist counter** — "1,247 dreamers waiting" (real number, updates from a backend or static config). Sits near the hero CTA. Builds quiet social proof without being loud.
2. **Launch window** — "launching spring 2026" or "iOS · q2 2026" — soft, no countdown ticker. The brand voice can't sustain a flashy countdown.
3. **Founders' wall** — small grid of first names / initials / one-line dream fragments from the first 100 members. Sits between Pricing and FAQ.
4. **Press strip** — "as featured in" logo strip. Empty for now, populates as press lands.
5. **Beta badge** — small gold dot + "now in private beta" in the nav. Removed at full launch.
6. **Founders' perk callout** — on the Twilight tier, add "$99 for the first 100 (47 left)" — only if you can actually enforce the cap.

---

## Launch metrics to track

| Metric | Phase | Target |
|---|---|---|
| Waitlist signups | Phase 2 → 5 | 500 by Phase 3, 2000 by Phase 5 |
| Waitlist → beta conversion | Phase 3 | ≥ 30% accept a TestFlight invite |
| D1 retention (beta) | Phase 3 | ≥ 60% open the app the day after install |
| D7 retention (beta) | Phase 3 | ≥ 30% logged a dream in the past 3 days |
| Waitlist → Twilight conversion | Phase 4 | ≥ 5% buy lifetime when offered |
| Product Hunt rank | Phase 5 | Top 5 of the day, top 10 of the week |
| Press hits | Phase 5 | 3 publications minimum |
| Email open rate | All phases | ≥ 45% (high-intent list, calm sender) |
| Unsubscribes | All phases | ≤ 1% per email |

---

## What we're explicitly NOT doing

- **No "build a referral wheel of fortune" tactics.** Not on brand.
- **No countdown timers with seconds ticking.** Calm, not urgent.
- **No fake scarcity.** "Only 47 left" only goes on the page if 47 actually remain.
- **No paid ads at launch.** Everything is owned + earned. Paid comes after we know which channels convert organically.
- **No app store keyword stuffing.** Title = "dream", subtitle = "see it to free it".
- **No emoji in product or marketing copy.** It's not the voice.
- **No "AI" front and center.** Mention it where it matters (the companion section). Lead with feeling, not technology.

---

## Open decisions that block this plan

These need answers before Phase 2 can start:

1. **Email provider** — Loops, Buttondown, ConvertKit, or Resend? (My vote: **Loops** for the templates + Buttondown for the writer-focused vibe. Pick one.)
2. **Domain** — `dream.app` is taken. Backup options: `dream.so`, `getdream.app`, `dreamthe.app`, `dream-journal.app`?
3. **Founders' wall consent** — opt-in checkbox in the waitlist form: "I'm okay with my first name appearing on the founders' wall."
4. **Backend for the waitlist counter** — static number updated weekly via redeploy, or live count from the email provider's API?
5. **Founding member cap** — 100 firm? Or 250? Or "the first 100 from each country"?
6. **Press exclusive** — willing to give one publication a 48-hour heads-up in exchange for an exclusive feature, or all-at-once?

Drop answers to these and we can lock the plan and start moving on Phase 2.
