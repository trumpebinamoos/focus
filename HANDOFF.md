# FOCUS (فوکوس) — project handoff

Read this file first, then open `index.html`. It is the complete state of the project as of 2026-12-05 (taken from the live Claude artifact).

## 1. What this is
A single-file personal planner web app, Persian (RTL, Jalali calendar), built with plain HTML/CSS/JS. No build step.
- Font: Vazirmatn (Google Fonts). Light and dark theme (`html[data-theme=dark]`).
- All data lives in one JS object `state`, saved in the browser's `localStorage` under the key `focus_app_v1`.
- A cloud-sync layer exists for these collections: projects, tasks, blocks, logs, meta, habits, hlogs, mlogs, pfiles, pnews. In a local copy the header shows "محلی".
- The owner is Persian-speaking: answer in Persian unless they write in another language.

## 2. How to continue in a new Claude chat
1. Upload these files (`index.html` + this file), or point Claude at this repository.
2. Tell Claude: "Read HANDOFF.md, then continue working on index.html." For best results use Claude with file creation / artifacts enabled so it can edit and publish the page.
3. Restore your real data (see section 3).

## 3. Your data (important)
The real data is NOT inside this zip: it lives in your browser (or your cloud sync).
- In the current app, click the **download icon in the header** ("خروجی پشتیبان") to save `focus-backup-YYYY-MM-DD.json`. It contains the whole state.
- In any copy of `index.html`, click the **upload icon** ("بازیابی از پشتیبان") and choose that JSON to restore everything.
- Do this before leaving the old chat. Keep the JSON together with this package.
- In a published Claude artifact, direct file downloads are blocked, so the export button uses the artifact `downloads` capability (declared on publish together with `db` and `user`). If downloading is unavailable, it shows the whole backup as text to copy and save as a `.json` file. In a plain browser copy of `index.html` the same fallback applies.

## 4. App structure (tabs, in order)
- **مراقبه** (default): today overview.
  - "چه خبر؟" box: write a news item; the app suggests which file (پرونده) it belongs to, or creates a new file.
  - "پیگیری پرونده‌ها": files whose follow-up date is today or overdue.
  - "تعهدات امروز", "در حال انجام" (live h:m:s counter for the open entry), "خلاصه روز" (always today; includes smart task suggestions).
  - A today-only timeline (06:00–23:00). Button "＋ ثبت شروع کار" opens a two-step modal (project chips or "آزاد", then task or free title). Starting a new entry closes the previous one at that moment.
  - Entry editing: only the **end time** is editable; the start is always the real moment you pressed start. Entries are tinted with the task's project color; overlapping entries sit side by side; short ones use compact layouts.
- **مشارطه**: the planner calendar (blocks of type `project` or `free`), 1-day or 2-day view, habits below it (each habit is a card; heat-map rows = weeks, columns = weekdays right-to-left, 40 days counted from the habit's start day).
- **محاسبه** (was "گزارش‌ها"): "بررسی روز" (plan from مشارطه vs reality from مراقبه, per day with navigation: summary numbers, two strips, per-task table with statuses), "هفته در یک نگاه" (Sankey-style flow chart), overview cards, project totals.
- **پروژه‌ها**: max 5 active projects, kanban per project (inbox / ready / doing / done), tasks have priority (Eisenhower keys `iu` `in` `nu` `nn`), estimate, deadline.
- **پرونده‌ها**: personal matters that are not projects. Each file: title, hashtags (at least one), status (باز / در انتظار / در جریان / بسته), optional follow-up date. Hashtag bubbles (size = number of files), one search box, flat list sorted by latest activity, detail view with "چه خبر" timeline. Hashtag duplicate prevention: same-spelling variants are auto-merged, similar spelling or built-in synonym groups (سفر/مسافرت…) are suggested.
- **بایگانی**: archived projects.
- Header: logo (focus ring), sync status, backup export/import, theme toggle. A floating ＋ button is context-aware: its action depends on the current tab.

## 5. Data model (`state`)
- `projects[]`: `{id,name,color,tasks[]}`; task: `{id,title,desc,status,priority,estimate,due,created}`
- `blocks[]`: planner blocks `{id,type,date,start,end,taskId,title}` (dates `YYYY-MM-DD`, times `HH:MM`)
- `mlogs[]`: مراقبه entries (real time) `{id,date,start,end|null,ts,title,taskId|null}`; migrated/manual entries may carry `from:'logs'` or `manual:true`
- `logs[]`: legacy timer records, frozen backup only. They were converted once into `mlogs` (ids prefixed `L`); flag `logsMigrated`.
- `habits[]`, `hlogs[]` (id `habitId|date`, status `main`/`emergency`)
- `pfiles[]` `{id,title,tags[],status,fu,created}`, `pnews[]` `{id,fid,text,ts}`

## 6. Working agreements with the owner
- Do only what is asked. Wait for an explicit go-ahead before changing the app; for new sections, agree on the spec first, then build.
- The owner rejected a full redesign of مراقبه: keep the current design and apply only the changes they request.
- Artifact comments: the owner sometimes sends comments from the artifact thread; reply in that thread.
- The old focus timer was removed on purpose; "real time" now comes only from مراقبه entries.

## 7. Pending / known issues
Open:
- The weekly report model (Sankey, style 2) still does not feel right; going back to the previous model was discussed. Needs a decision with the owner.
- Cloud/online version idea (from the owner's own roadmap): Supabase auth + per-user state, hosting on Vercel or Cloudflare Pages, data moved via the JSON backup. Likely unneeded while the app runs as a Claude artifact, whose database already syncs.

Fixed on 2026-12-05 (were items 1, 3 and 4):
- Short calendar blocks in مشارطه now render at their true height, with compact layouts (`.sm` / `.xs` / `.xxs`) and the time shown in a tooltip.
- Smart suggestions now score priority with the `iu/in/nu/nn` keys (`priKey`): `iu` +25, `in` +15.
- The leftover-habit chips in "خلاصه روز" now call `goHabits()`, which opens مشارطه (where habits live).

## 9. Website version (GitHub Pages + Supabase), added 2026-12-05
- Outside Claude (no `window.claude`), `index.html` loads supabase-js from jsDelivr and uses Supabase Auth (email + password) and the table `public.focus_state` (one row per user: `user_id`, `data` jsonb = whole `state`, `updated_at`). SQL with row level security: `supabase/schema.sql`.
- Inside the Claude artifact nothing changes: the old artifact `db` sync is used and Supabase is never loaded.
- localStorage stays the offline cache. `focus_sync_meta` = `{uid, at, dirty}`: unsent changes are pushed on next login/online; a fresh device with local data and an account with online data asks which to keep. Saves are debounced (~1.2 s); on tab focus the app re-reads the cloud row.
- Login screen: ورود / ثبت‌نام / رمز را فراموش کرده‌ام / «فعلاً بدون حساب». The sync badge in the header opens the data menu (account, backup, logout). Logout clears this device's local copy.

## 8. Files in this repository
- `index.html` — the full app, latest version, copied verbatim from the live Claude artifact on 2026-12-05. (Older packages called it `focus.html`.)

Changes since the 2026-12-04 package:
- The floating ＋ button is context-aware per tab.
- Short planner blocks in مشارطه display correctly (true height, compact classes, time in tooltip).
- The habits chip in "خلاصه روز" goes to مشارطه.
- Smart suggestions score `iu/in/nu/nn` priorities (`iu` +25, `in` +15).

The personal data backup (`focus-backup-*.json`) is deliberately NOT in this repository.
- `HANDOFF.md` — this file.
- `supabase/schema.sql` — table + RLS for the website version.
- `previews/` — design samples with fake data: `day-review-samples.html` (3 chart ideas for بررسی روز), `files-tab-preview.html` (the پرونده‌ها design that was built), `moraqebe-redesign-rejected.html` (rejected, kept for reference only).
