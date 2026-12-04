# ParentBridge

**ParentBridge** is a cross-platform school-to-home communication and academic tracking system that connects **School Administrators**, **Teachers**, and **Parents** in real time. It pairs a **React + TypeScript** web portal for school staff with a **Flutter** mobile application for parents, backed by **Supabase** (PostgreSQL, Authentication, and real-time data access) and unified by a **Google Stitch** design system.

---

## Table of Contents

1. [Introduction & Problem Statement](#1-introduction--problem-statement)
2. [Project Use Cases](#2-project-use-cases)
3. [Tech Stack](#3-tech-stack)
4. [Repository Structure](#4-repository-structure)
5. [System Architecture & Application Flow](#5-system-architecture--application-flow)
6. [UI/UX Design Guidelines (from Stitch)](#6-uiux-design-guidelines-from-stitch)
7. [Screenshots](#7-screenshots)
   - [Mobile App (Parent Portal — Flutter)](#mobile-app-parent-portal--flutter)
   - [Web Dashboard (Admin & Teacher Portals — React)](#web-dashboard-admin--teacher-portals--react)
8. [Installation & Setup Guide](#8-installation--setup-guide)
   - [Prerequisites](#prerequisites)
   - [Web Dashboard Setup (React + Vite)](#web-dashboard-setup-react--vite)
   - [Mobile App Setup (Flutter)](#mobile-app-setup-flutter)

---

## 1. Introduction & Problem Statement

Schools often rely on fragmented channels—paper diaries, spreadsheets, and ad-hoc messaging groups—to communicate attendance, exam performance, and notices to families. **ParentBridge** centralizes these workflows into two purpose-built clients sharing a single Supabase backend:

- **Web Dashboard (`web/`)**: A role-gated management suite for **Administrators** (managing users, classes, subjects, student enrollment, link codes, and school-wide announcements/reports) and **Teachers** (marking daily attendance, reviewing attendance history, creating exams, entering & publishing marks, and posting class announcements).
- **Mobile Application (`mobile/`)**: A lightweight, parent-focused **Flutter** app where guardians link one or more children using a school-issued **Roll Number + Link Code**, monitor daily attendance, inspect published exam scorecards, and read school/class announcements.

---

## 2. Project Use Cases

### School Administrator (Web — `/admin/*`)
- **School Overview:** Monitor live KPIs for total students, teachers, linked parents, and today's attendance percentage, plus recent activity feed and quick actions.
- **User Management:** Create, search, filter, and edit **Teacher** and **Parent** accounts (`AdminUsersPage`, `AdminAddEditUserPage`), including active/inactive status control.
- **Parents & Linked Children:** View every parent account, inspect which children are connected (`parent_students`), disconnect links, or connect additional students (`AdminParentsPage`).
- **Teachers & Classes:** Switch between **By Teacher** and **By Class** views to see class assignments (`classes.teacher_id`), assign/reassign teachers, or unassign classes (`AdminTeachersClassesPage`).
- **Classes & Subjects:** Configure academic classes/sections, assign class teachers, and manage subjects.
- **Student Enrollment & Parent Link Codes:** Enroll students with roll numbers and generate unique 8-character **Parent Link Codes** (`K7P2M9QX`) that parents use to securely claim their child in the mobile app.
- **School-Wide Announcements & Reports:** Publish announcements targeted to all parents or specific classes, and review school-wide attendance and academic reports.

### Teacher (Web — `/teacher/*`)
- **Teacher Dashboard:** View assigned classes, daily attendance status, pending exams to publish, and recent class activity.
- **Daily Attendance Marking:** Select a class and date, mark each student as **Present**, **Absent**, **Late**, or **Leave** (with bulk actions), and persist records to Supabase.
- **Attendance History:** Filter and audit historical attendance records by class and date range.
- **Exams & Results Management:** Create exams by term and class, enter subject-wise marks per student (`TeacherEnterResultsPage`), and toggle **Publish** so results become visible to parents.
- **Class Announcements & Reports:** Post class-targeted updates and review class-level attendance/performance summaries.

### Parent (Mobile — Flutter App)
- **Animated Startup Loading Screen:** Branded `LoadingScreen` initializes Supabase/Firebase, checks session validity, and routes to Home or Login.
- **Parent-Only Sign-In:** Authenticate with email/password. Staff accounts (`admin` / `teacher`) are automatically blocked from the mobile app and directed to the web portal; inactive accounts are prevented from signing in.
- **Multi-Child Linking & Switching:** Link one or more children via **Roll Number + 8-character Link Code** (`LinkChildScreen`), and switch active child context anytime (`ChildSelectorScreen`).
- **Home Dashboard:** At-a-glance summary of the active child's attendance percentage, latest published exam score, today's attendance status banner, and recent announcements.
- **Attendance Tracker:** Circular progress summary, tonal Present/Absent/Late breakdown, and daily attendance log with status badges.
- **Exam Results & Subject Breakdown:** Filter by term/subject, view aggregate scorecards, and tap into `ResultDetailScreen` for subject-by-subject bars, percentages, and grades.
- **Announcements & Push Notifications:** Read school/class announcements (`AnnouncementDetailScreen`), receive real-time **FCM push notifications** triggered from Supabase for new announcements, updated marks, and published results, toggle notifications or Dark/Light mode in `SettingsScreen`, or sign out.

---

## 3. Tech Stack

| Layer | Technology | Version / Package | Purpose |
| :--- | :--- | :--- | :--- |
| **Mobile Framework** | Flutter & Dart | Dart SDK `^3.13.4` | Cross-platform iOS / Android parent app |
| **Mobile Backend SDK** | `supabase_flutter` | `^2.18.3` | Auth, PostgREST queries, session persistence |
| **Mobile Typography** | `google_fonts` | `^9.0.0` | `Red Hat Display`, `Radio Canada Big`, `Spline Sans Mono` |
| **Mobile State** | `ChangeNotifier` + `InheritedNotifier` | `AppState` / `AppStateScope` | Lightweight reactive state management |
| **Push Notifications** | Firebase Cloud Messaging + Local Notifications | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` | Android/iOS FCM token sync & heads-up alerts |
| **Web Framework** | React + TypeScript | React `^19.3.1`, TS `~7.0.2` | Admin & Teacher web portal |
| **Web Build & Lint** | Vite + Oxlint | Vite `^8.3.6`, Oxlint `^1.90.0` | Fast HMR dev server, production bundling, linting |
| **Web Routing** | `react-router-dom` | `^7.18.7` | Role-guarded `/admin/*` and `/teacher/*` routes |
| **Web Styling** | Tailwind CSS + `@tailwindcss/forms` | Tailwind `^3.4.0` | Stitch design tokens, responsive dashboard shell |
| **Web Backend SDK** | `@supabase/supabase-js` | `^2.119.2` | Auth, database CRUD, role resolution |
| **Backend & Database** | Supabase | PostgreSQL + Auth | Shared backend (`profiles`, `classes`, `subjects`, `students`, `parent_students`, `attendance`, `exams`, `announcements`) |
| **Web Hosting** | Netlify | `web/netlify.toml` | SPA redirect rules (`/* -> /index.html`) and build config |
| **UI/UX Design** | Google Stitch | `DESIGN_V2` | Mobile & Web design systems and screen specifications |

---

## 4. Repository Structure

```text
Parent_Bridge/
├── README.md                          # Project documentation & setup guide
├── docs/
│   └── screenshots/
│       ├── mobile/                    # Rendered Stitch mobile screens (390×884)
│       └── web/                       # Rendered Stitch web screens (1280×1024 / 1280×1088)
├── mobile/                            # Flutter Parent Mobile Application
│   ├── pubspec.yaml
│   └── lib/
│       ├── main.dart                  # App entrypoint & Supabase initialization
│       ├── config/
│       │   └── supabase_config.dart   # Supabase URL & publishable key
│       ├── models/
│       │   └── parent_bridge_models.dart
│       ├── navigation/
│       │   └── app_router.dart        # Named routes & MainShellScreen (4-tab bottom nav)
│       ├── screens/                   # Login, Home, Attendance, Results, Announcements, Link Child, etc.
│       ├── services/
│       │   ├── push_notification_service.dart  # FCM & local notification handler
│       │   └── supabase_repository.dart
│       ├── state/                     # AppState & AppStateScope
│       ├── theme/                     # AppColors (Light & Dark), AppTypography, AppTheme
│       └── widgets/                   # Reusable PbAppBar, PbBadge, PbButton, PbCard, PbInputField
├── supabase/                          # Supabase Backend Automation
│   ├── functions/send-push-notification/index.ts  # FCM HTTP v1 Edge Function
│   └── migrations/20261202_push_notifications.sql # pg_net triggers on announcements, results & exams
└── web/                               # React + TypeScript Admin & Teacher Web Portal
    ├── package.json
    ├── tailwind.config.js             # Stitch color, typography, spacing & motion tokens
    ├── DESIGN.md                      # Canonical Stitch Design System specification
    ├── netlify.toml                   # Netlify SPA deployment configuration
    ├── .env.example                   # Environment variable template
    └── src/
        ├── App.tsx                    # BrowserRouter + RequireRole guards
        ├── context/AuthContext.tsx    # Supabase session & profile role provider
        ├── lib/supabase.ts            # Supabase client & DB row interfaces
        ├── components/
        │   ├── layout/DashboardLayout.tsx
        │   └── ui/                    # Badge, Button, DataTable, FormFields, MetricCard, PageHeader
        └── pages/
            ├── LoginPage.tsx
            ├── admin/                 # Overview, Users, Parents, Teachers & Classes, Classes & Subjects, Students, Announcements, Reports
            └── teacher/               # Dashboard, Mark Attendance, Attendance History, Exams & Results, Enter Results, Announcements, Reports
```

---

## 5. System Architecture & Application Flow

### High-Level Architecture & Role Routing

```mermaid
flowchart TD
    User["User"] --> Web["React Web Portal (Vite + Tailwind)"]
    User --> Mobile["Flutter Mobile App"]

    Web --> Auth["Supabase Auth & Profiles"]
    Mobile --> Auth

    Auth -->|"role == admin"| Admin["Admin Portal (/admin/*)"]
    Auth -->|"role == teacher"| Teacher["Teacher Portal (/teacher/*)"]
    Auth -->|"role == parent (Web)"| BlockWeb["Redirect to /login"]
    Auth -->|"role == parent (Mobile)"| Parent["Parent Main Shell (/main)"]
    Auth -->|"role != parent (Mobile)"| BlockMob["Sign Out & Show Staff Notice"]

    Admin --> DB["Supabase PostgreSQL"]
    Teacher --> DB
    Parent --> DB
```

### Core End-to-End Workflows

1. **Authentication & Role Enforcement**
   - **Web (`web/src/context/AuthContext.tsx` & `App.tsx`):** Signs in via `supabase.auth.signInWithPassword`, loads the user's row from `profiles`, and enforces `RequireRole` (`admin` -> `/admin/overview`, `teacher` -> `/teacher/dashboard`).
   - **Mobile (`mobile/lib/services/supabase_repository.dart`):** Signs in via Supabase Auth, verifies `profile.role == 'parent'` and `profile.isActive == true`, then loads linked children and announcements into `AppState`.

2. **Student Enrollment & Parent-Child Linking Flow**
   - An **Admin** creates a student in `AdminAddStudentPage`, which generates a unique 8-character `link_code` (displayed in `Spline Sans Mono`).
   - The school shares the **Roll Number** and **Link Code** with the parent.
   - The **Parent** opens **Link Child** (`LinkChildScreen`) in the Flutter app, enters both values, and creates a verified link in `parent_students`.

3. **Attendance & Exam Publishing Flow**
   - A **Teacher** marks daily attendance in `TeacherMarkAttendancePage` (`present`, `absent`, `late`, `leave`) or enters exam marks in `TeacherEnterResultsPage` and toggles the exam's `is_published` flag.
   - **Parents** immediately see updated attendance percentages, today's status, and published subject-level exam scorecards in the mobile app.

---

## 6. UI/UX Design Guidelines (from Stitch)

Both clients strictly implement the **ParentBridge Design System** authored in Google Stitch:
- **Stitch Mobile Project:** *Mobile App Design System* (`projects/2130712013748422277`)
- **Stitch Web Project:** *Complete Web UI Suite* (`projects/6391730012776563516`)
- **Token Reference:** [web/DESIGN.md](file:///e:/University/Projects/Mobile%20Application%20Development/Parent_Bridge/web/DESIGN.md), [web/tailwind.config.js](file:///e:/University/Projects/Mobile%20Application%20Development/Parent_Bridge/web/tailwind.config.js), [mobile/lib/theme/app_colors.dart](file:///e:/University/Projects/Mobile%20Application%20Development/Parent_Bridge/mobile/lib/theme/app_colors.dart), and [mobile/lib/theme/app_typography.dart](file:///e:/University/Projects/Mobile%20Application%20Development/Parent_Bridge/mobile/lib/theme/app_typography.dart).

### Color Palette

| Role | Token | Light Hex | Dark Hex | Usage |
| :--- | :--- | :--- | :--- | :--- |
| **Brand Anchor** | `primary` | `#1D4ED8` | `#B7C4FF` | Active sidebar item, app bar, links, focus rings |
| **Primary Container** | `primary-container` | `#DBEAFE` | `#1D4ED8` | Portal badges, metric icon tiles, secondary buttons |
| **Action Trigger** | `secondary` | `#006A61` | `#6BD8CB` | Primary CTAs (`Save attendance`, `Add student`, `Publish`), active bottom nav tab |
| **Secondary Container** | `secondary-container` | `#CCFBF1` | `#006A61` | Teacher portal badge, secondary action surfaces |
| **Canvas** | `background` | `#F8FAFF` | `#031427` | Root page background |
| **Surface** | `surface` | `#FFFFFF` | `#0B1C30` | Cards, top bar, data tables, form panels |
| **Nav Rail / Hover** | `surface-container-low` | `#EFF4FF` | `#102034` | Left navigation sidebar, table row hover |
| **Hairline Border** | `outline-variant` | `#CBD5E1` | `#334155` | `1px` card, table, header, and sidebar dividers |
| **Success** | `success` / `success-container` | `#15803D` / `#DCFCE7` | — | Present, active, published badges, link-code card |
| **Warning** | `warning` / `warning-container` | `#B45309` / `#FEF3C7` | — | Late, draft, pending states |
| **Error** | `error` / `error-container` | `#BA1A1A` / `#FFDAD6` | `#FFB4AB` / `#93000A` | Absent, inactive, validation errors |
| **Accent** | `lavender-container` | `#F3E8FF` (`#4C1D95` text) | — | Attendance % and exam metric icon tiles |

### Typography & Numeric Rules

- **Display & Headlines (`Red Hat Display`):** `display-md` (`36px/700`), `display-md-mobile` (`28px/700`), `headline-lg` (`28px/700`), `headline-md` (`22px/700`), `title-lg` (`18px/600`).
- **UI, Controls & Body (`Radio Canada Big`):** `title-md` (`16px/600`), `body-lg` (`15px/400`), `body-md` (`14px/400`), `label-lg` (`14px/600`), `label-md` (`13px/500`), `label-sm` (`12px/500`).
- **Monospace (`Spline Sans Mono`):** `mono-lg` (`28px/700`, `1.5px` tracking) for Parent Link Codes; `mono-md` (`14px/600`) for Student Roll Numbers.
- **Icons:** `Material Symbols Outlined` (`wght 100..700`).
- **Tabular Figures:** `tabular-nums` (`FontFeature.tabularFigures()` in Flutter) is applied to all attendance percentages, marks, roll numbers, timestamps, and KPI counts.

### Layout, Spacing & Motion

- **Spacing Scale (`4px`/`8px` base):** `gutter-xs` (`4px`), `gutter-sm` (`8px`), `gutter-md` (`16px`), `gutter-lg` (`24px`), `gutter-xl` (`32px`), `section` (`32px`).
- **Corner Radii:** `sm` (`4px`), `DEFAULT` (`8px` for buttons, inputs, nav items), `md` (`12px` for cards, tables, form panels), `lg` (`16px`), `full` (`9999px` for status pills and avatars).
- **Elevation:** Tonal surface contrast + `1px` `outline-variant` borders instead of heavy drop shadows.
- **Motion:** Crisp `120ms ease-out` (`state-change`) for hovers, toggles, and nav transitions; `200ms cubic-bezier(0.2, 0, 0, 1)` (`surface-enter`) for surfaces.

---

## 7. Screenshots

All screenshots below are rendered directly from the **Google Stitch** UI specifications (`390×884` for Mobile, `1280×1024` / `1280×1088` for Web).

### Mobile App (Parent Portal — Flutter)

| 0. Loading | 1. Login | 2. Home |
| :---: | :---: | :---: |
| ![Mobile Loading](docs/screenshots/mobile/00_loading.png) | ![Mobile Login](docs/screenshots/mobile/01_login.png) | ![Mobile Home](docs/screenshots/mobile/02_home.png) |
| Animated brand mark & session bootstrap | Hero header sign-in with inline password reset | Active child switcher, Bento KPIs & recent updates |

| 3. Attendance | 4. Results | 5. Announcements |
| :---: | :---: | :---: |
| ![Mobile Attendance](docs/screenshots/mobile/03_attendance.png) | ![Mobile Results](docs/screenshots/mobile/04_results.png) | ![Mobile Announcements](docs/screenshots/mobile/05_announcements.png) |
| Circular progress hero & tonal Present/Absent/Late tiles | Term/subject filters, aggregate banner & progress bars | Filterable announcement feed with unread indicators |

| 6. Link Child | 7. Child Selector | 8. Result Detail |
| :---: | :---: | :---: |
| ![Mobile Link Child](docs/screenshots/mobile/06_link_child.png) | ![Mobile Child Selector](docs/screenshots/mobile/07_child_selector.png) | ![Mobile Result Detail](docs/screenshots/mobile/08_result_detail.png) |
| Claim student via Roll Number + 8-char Link Code | Switch active student profile or link another child | Full exam scorecard, subject bars & Download/Share |

| 9. Announcement Detail | 10. Settings | |
| :---: | :---: | :---: |
| ![Mobile Announcement Detail](docs/screenshots/mobile/09_announcement_detail.png) | ![Mobile Settings](docs/screenshots/mobile/10_settings.png) | |
| Full notice body with official verified footer | Dark/Light mode & notification toggles, account links | |

---

### Web Dashboard (Admin & Teacher Portals — React)

#### Authentication & Admin Portal

| Web Login (`1280×1024`) | Admin — Overview (`1280×1088`) |
| :---: | :---: |
| ![Web Login](docs/screenshots/web/01_login.png) | ![Admin Overview](docs/screenshots/web/02_admin_overview.png) |
| Split-screen Cobalt Blue brand panel + centered auth card | School-wide KPIs, recent activity feed, and quick actions |

| Admin — Users (`1280×1088`) | Admin — Parents (`1280×1088`) |
| :---: | :---: |
| ![Admin Users](docs/screenshots/web/03_admin_users.png) | ![Admin Parents](docs/screenshots/web/09_admin_parents.png) |
| Staff & parent directory with role/status badges | Parent-child connection management with Disconnect & Connect Child |

| Admin — Teachers & Classes (`1280×1088`) | Admin — Students (`1280×1088`) |
| :---: | :---: |
| ![Admin Teachers and Classes](docs/screenshots/web/10_admin_teachers_classes.png) | ![Admin Students](docs/screenshots/web/04_admin_students.png) |
| By-Teacher & By-Class views to assign, reassign, or unassign classes | Student roster with roll numbers & link-code status |

| Admin — Add Student (`1280×1088`) |
| :---: |
| ![Admin Add Student](docs/screenshots/web/05_admin_add_student.png) |
| Enrollment form paired with the `success-container` Parent Link Code card |

#### Teacher Portal

| Teacher — Dashboard (`1280×1088`) | Teacher — Mark Attendance (`1280×1088`) |
| :---: | :---: |
| ![Teacher Dashboard](docs/screenshots/web/06_teacher_dashboard.png) | ![Teacher Mark Attendance](docs/screenshots/web/07_teacher_mark_attendance.png) |
| Assigned class overview, pending tasks, and quick navigation | Class & date filter bar with per-student Present/Absent/Late/Leave controls |

| Teacher — Exams & Results (`1280×1088`) |
| :---: |
| ![Teacher Exams & Results](docs/screenshots/web/08_teacher_exams_results.png) |
| Exam list with Draft/Published status badges and marks entry triggers |

---

## 8. Installation & Setup Guide

### Prerequisites

- **Git** — Clone the repository:
  ```bash
  git clone https://github.com/Hafeez-Programmer/Parent_Bridge.git
  cd Parent_Bridge
  ```
- **Node.js** (v20+ LTS recommended) & **npm** — for the React web dashboard
- **Flutter SDK** (with **Dart SDK `^3.13.4`**) — for the Flutter mobile app
- **Android Studio / Xcode / Chrome** — for running the Flutter app on an emulator, physical device, or web
- A **Supabase** project with your database schema (`profiles`, `classes`, `subjects`, `students`, `parent_students`, `attendance`, `exams`, `announcements`) and **Project URL** + **Publishable (anon) Key**

---

### Web Dashboard Setup (React + Vite)

1. **Navigate to the `web/` directory:**
   ```bash
   cd web
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Configure environment variables:**
   Copy `.env.example` to `.env.local` and fill in your Supabase credentials:
   ```bash
   cp .env.example .env.local
   ```
   Edit `web/.env.local`:
   ```env
   VITE_SUPABASE_URL=https://your-project-ref.supabase.co
   VITE_SUPABASE_PUBLISHABLE_KEY=your-publishable-key
   ```

4. **Start the development server:**
   ```bash
   npm run dev
   ```
   Open the local URL printed by Vite (typically `http://localhost:5173`) and sign in with an **Admin** or **Teacher** account.

5. **Lint, type-check, and build for production:**
   ```bash
   npm run lint
   npm run build
   npm run preview
   ```
   > **Deployment Note:** `web/netlify.toml` is preconfigured for Netlify SPA hosting (`npm run build` -> `dist/`, with `/* -> /index.html` redirects). Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` in your hosting provider's environment settings.

---

### Mobile App Setup (Flutter)

1. **Navigate to the `mobile/` directory:**
   ```bash
   cd mobile
   ```

2. **Verify your Flutter environment:**
   ```bash
   flutter doctor
   ```

3. **Install Dart/Flutter dependencies:**
   ```bash
   flutter pub get
   ```

4. **Configure Supabase credentials:**
   Open [mobile/lib/config/supabase_config.dart](file:///e:/University/Projects/Mobile%20Application%20Development/Parent_Bridge/mobile/lib/config/supabase_config.dart) and set your Supabase Project URL and Publishable Key:
   ```dart
   abstract final class SupabaseConfig {
     static const String url = 'https://your-project-ref.supabase.co';
     static const String publishableKey = 'your-publishable-key';
   }
   ```

5. **Run the app on an emulator or connected device:**
   ```bash
   flutter run
   ```
   Sign in using a **Parent** account (staff accounts are restricted to the web dashboard).

6. **Run static analysis and tests:**
   ```bash
   flutter analyze
   flutter test
   ```

7. **Build a release APK (Android):**
   ```bash
   flutter build apk --release
   ```
