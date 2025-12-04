# Context for Next Prompt

## Current State
The application has undergone a complete UI refactor to an "Enterprise-Grade" design system inspired by Shadcn UI. An Admin Panel has been implemented for user management.

## Design System
- **Tailwind CSS** is the core styling engine.
- **CSS Variables** in `index.css` define the color palette (Slate/Blue theme).
- **Utility Classes**: We rely on custom utility classes like `.btn-primary`, `.card`, `.input` defined in `index.css` rather than inline Tailwind classes for common components. **Use these classes for any new UI elements.**

## Component Architecture
- **Authentication**: `Login.jsx` and `Signup.jsx` use a specific centered card layout.
- **Main App**: Uses `Layout.jsx` with a sidebar and sticky header.
- **Data Display**: Components use `lucide-react` for icons and `recharts` (if applicable) for charts.
- **AI Integration**: `NewsAnalysis.jsx` contains logic to parse Markdown-like responses from the backend. **Do not break the `parseAnalysisText` function** if modifying this component.
- **Admin Panel**: `AdminPanel.jsx` is protected by `is_super_Admin` check. Uses modal components for CRUD operations.

## Hook Pattern (React Query)
The application uses React Query with custom hooks. Follow this pattern for new data fetching:
```javascript
// In src/hooks/useExample.js
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import axios from 'axios';
import { API_BASE_URL } from '../config/config';

// API call function
const fetchData = async () => {
  const response = await axios.get(`${API_BASE_URL}/example`);
  return response.data;
};

// Custom hook
export function useExampleData() {
  return useQuery({
    queryKey: ['exampleData'],
    queryFn: fetchData,
    staleTime: 30000,
  });
}

// Mutation hook
export function useCreateExample() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data) => axios.post(`${API_BASE_URL}/example`, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['exampleData'] });
    },
  });
}
```

## Backend Assumptions
- The frontend expects the AI (Claude) to return Markdown-formatted text with headers (`###`), bold text (`**text**`), and lists.
- The frontend expects standard JSON structures for stock data.
- Admin endpoints are protected by `get_current_admin_user` dependency which checks `is_super_Admin`.

## User Model Fields
- `username`, `first_name`, `last_name`, `email`
- `hashed_password` (optional for OAuth users)
- `is_active`, `is_verified`, `is_super_Admin`
- `ai_access_blocked` - Block user from accessing AI features
- `auth_provider` - "email" or "google"
- `google_id`, `profile_picture` (for Google OAuth)

## Admin Panel Features
- **Dashboard Stats**: Total users, active, verified, admins, AI blocked
- **User Table**: Search, filter, inline actions
- **CRUD Operations**: Create, Edit, Delete users via modals
- **Password Management**: Admin can reset any user's password
- **AI Access Control**: Toggle AI access per user

## Next Steps (If applicable)
- If adding new pages, follow the pattern in `Dashboard.jsx` (Page Title -> Content Grid).
- Maintain the "Enterprise" look: avoid large gradients, use subtle borders (`border-border`) and shadows (`shadow-sm`).
- To make a user admin: Set `is_super_Admin: true` in the database.

