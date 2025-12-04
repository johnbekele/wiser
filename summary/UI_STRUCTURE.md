# UI Design System & Structure

## Design Philosophy
The Wise Trade application has been redesigned with an "Enterprise-Grade" aesthetic, focusing on:
- **Clarity & Minimalism**: Removing unnecessary gradients and visual noise.
- **Consistency**: Using a strict design system for colors, typography, and spacing.
- **Professionalism**: Adopting a neutral color palette (Slate/Gray) with a focused Primary Blue brand color.
- **Accessibility**: High contrast text, clear focus states, and semantic HTML.

## Core Design Tokens

### Colors (Tailwind CSS Variables)
The application uses CSS variables for theming, allowing for easy dark mode implementation in the future.

- **Background**: White / Very light gray (`bg-background`, `bg-muted/40`)
- **Foreground**: Dark slate (`text-foreground`)
- **Primary**: Professional Blue (`bg-primary`) - Used for main actions and branding.
- **Secondary**: Light gray/blue (`bg-secondary`) - Used for secondary actions and backgrounds.
- **Destructive**: Red (`text-destructive`) - For errors and critical actions.
- **Muted**: Gray (`text-muted-foreground`) - For secondary text and descriptions.
- **Border**: Subtle gray (`border-border`) - For card outlines and dividers.

### Typography
- **Font**: Inter (System UI fallback)
- **Weights**: Regular (400), Medium (500), Semibold (600), Bold (700)
- **Hierarchy**: Clear distinction between Headings (h1, h2, h3) and body text.

### Component Library (Shadcn-inspired)
We implemented a set of utility classes in `index.css` that mimic the Shadcn UI library:

- `.btn`: Base button class with variants (`.btn-primary`, `.btn-secondary`, `.btn-outline`, `.btn-ghost`).
- `.card`: Clean container with subtle border and shadow.
- `.card-header`, `.card-content`, `.card-footer`: Structured sections within cards.
- `.input`: Standardized form input with focus rings.
- `.label`: Standardized label styling.
- `.badge`: Small status indicators.

## Page Structures

### Authentication (`Login`, `Signup`)
- **Layout**: Centered single-column layout.
- **Style**: Clean card on a muted background.
- **Feedback**: Inline error messages and loading states.

### Application Shell (`Layout`)
- **Header**: Sticky top bar with logo, user profile, and mobile menu toggle.
- **Sidebar**: Fixed (desktop) / Slide-over (mobile) navigation.
- **Main Content**: Centered container with max-width for readability.

### Dashboard (`Dashboard`)
- **Header**: Page title and primary actions (Refresh).
- **Grid**: Responsive grid for Market Movers and Watchlist.
- **Cards**: Data-rich cards showing key metrics without visual clutter.

### News Analysis (`NewsAnalysis`)
- **Input**: Clear search bar with "Analyze" action.
- **Results Display**: 
  - Structured parsing of AI Markdown response.
  - Visual hierarchy using bold titles, icons for sections, and clear spacing.
  - Removed rainbow gradients in favor of clean, accented sections.

## Backend Integration
- **AI Response Handling**: The frontend is designed to parse structured Markdown from the backend (headers, lists, bold text) and render it semantically.
- **Market Data**: Components gracefully handle loading and error states from the Yahoo Finance / Alpha Vantage APIs.

## Admin Panel (`AdminPanel`)
- **Access Control**: Only visible to users with `is_super_Admin: true`
- **Layout**: Uses the main `Layout` component with sidebar
- **Header**: Page title with Shield icon, Refresh and Add User buttons
- **Stats Grid**: 5 metric cards showing user statistics
- **User Table**:
  - Search bar for filtering
  - Columns: User (avatar + name), Email, Status, AI Access, Role, Actions
  - Status badges: Verified (green), Pending (amber)
  - AI Access: Clickable badge to toggle (green for allowed, red for blocked)
  - Role: Admin badge (primary) or "User" text
  - Actions: Edit, Change Password, Delete buttons
- **Modals**:
  - Create User: Form with name, username, email, password, admin toggle, AI block toggle
  - Edit User: Similar form with current values pre-filled
  - Change Password: New password and confirm password fields
  - Delete Confirmation: Warning message with Cancel/Delete buttons

## Navigation (Admin-specific)
- **Header**: "Admin" button appears next to user name (desktop only)
- **Sidebar**: "Admin Panel" link appears below main navigation (visible on both desktop and mobile)
- **User Badge**: "ADMIN" badge shown next to admin users' names in header

