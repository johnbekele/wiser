# Wise Trade Frontend - Comprehensive Function & Component Documentation

## Table of Contents

- [1. Overview](#1-overview)
- [2. Dependencies and Tools](#2-dependencies-and-tools)
- [3. Application Entry Point](#3-application-entry-point)
- [4. Configuration](#4-configuration)
- [5. Services (API Layer)](#5-services-api-layer)
  - [5.1 Stock API Service](#51-stock-api-service)
  - [5.2 News API Service](#52-news-api-service)
- [6. Custom Hooks](#6-custom-hooks)
  - [6.1 useStocks Hook](#61-usestocks-hook)
  - [6.2 useNews Hook](#62-usenews-hook)
- [7. Context (Global State)](#7-context-global-state)
  - [7.1 AuthContext](#71-authcontext)
- [8. Components](#8-components)
  - [8.1 Layout Component](#81-layout-component)
  - [8.2 StockCard Component](#82-stockcard-component)
  - [8.3 StockSearch Component](#83-stocksearch-component)
  - [8.4 StockChart Component](#84-stockchart-component)
- [9. Pages](#9-pages)
  - [9.1 Dashboard Page](#91-dashboard-page)
  - [9.2 StockDetail Page](#92-stockdetail-page)
  - [9.3 NewsAnalysis Page](#93-newsanalysis-page)
  - [9.4 Login Page](#94-login-page)
  - [9.5 Signup Page](#95-signup-page)
  - [9.6 Email Verification Page](#96-email-verification-page)
- [10. Data Flow Architecture](#10-data-flow-architecture)
- [11. State Management](#11-state-management)
- [12. Styling System](#12-styling-system)
- [13. API Request Flow](#13-api-request-flow)

---

## 1. Overview

The Wise Trade frontend is a **Single Page Application (SPA)** built with:

- **React 18** - UI component library
- **Vite** - Fast build tool and dev server
- **React Query** - Server state management
- **React Router** - Client-side routing
- **Tailwind CSS** - Utility-first styling
- **Axios** - HTTP client

### Architecture Pattern

```
User Interaction
      ↓
   Component (UI)
      ↓
   Custom Hook (useStocks, useNews)
      ↓
   React Query (caching, refetching)
      ↓
   API Service (axios calls)
      ↓
   Backend API (/api/*)
```

---

## 2. Dependencies and Tools

### Core Dependencies

| Package | Version | Purpose | Why Used |
|---------|---------|---------|----------|
| `react` | 18.3.1 | UI library | Component-based UI development |
| `react-dom` | 18.3.1 | DOM rendering | Renders React to browser DOM |
| `react-router-dom` | 6.30.2 | Routing | Client-side navigation without page reload |

### State Management

| Package | Version | Purpose | Why Used |
|---------|---------|---------|----------|
| `@tanstack/react-query` | 5.28.4 | Server state | Caching, background refetching, request deduplication |
| `@tanstack/react-query-devtools` | 5.28.4 | Debugging | Inspect React Query cache in development |

### HTTP & Data

| Package | Version | Purpose | Why Used |
|---------|---------|---------|----------|
| `axios` | 1.13.2 | HTTP client | Promise-based HTTP with interceptors |
| `recharts` | 2.15.4 | Charts | Composable chart components |

### UI & Styling

| Package | Version | Purpose | Why Used |
|---------|---------|---------|----------|
| `tailwindcss` | 3.4.18 | CSS framework | Utility-first, rapid UI development |
| `lucide-react` | 0.379.0 | Icons | Modern, customizable icon set |
| `autoprefixer` | 10.4.22 | CSS processing | Browser compatibility |

### Build Tools

| Package | Version | Purpose | Why Used |
|---------|---------|---------|----------|
| `vite` | 4.5.3 | Build tool | Fast HMR, ESM-native bundling |
| `@vitejs/plugin-react` | 4.0.0 | React plugin | JSX transformation, Fast Refresh |
| `postcss` | 8.5.6 | CSS processing | Tailwind CSS integration |

---

## 3. Application Entry Point

### File: `src/main.jsx`

```jsx
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.jsx'
import './index.css'

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
```

**Purpose**: Bootstrap React application

**Why StrictMode**: Highlights potential problems in development

---

### File: `src/App.jsx`

```jsx
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { AuthProvider } from './context/AuthContext'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 1000 * 60 * 5,     // 5 minutes
      gcTime: 1000 * 60 * 30,       // 30 minutes
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
})

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <Router>
          <Routes>
            <Route path="/login" element={<Login />} />
            <Route path="/signup" element={<Signup />} />
            <Route path="/" element={<Layout><Dashboard /></Layout>} />
            <Route path="/stock/:symbol" element={<Layout><StockDetail /></Layout>} />
            <Route path="/news" element={<Layout><NewsAnalysis /></Layout>} />
          </Routes>
        </Router>
      </AuthProvider>
    </QueryClientProvider>
  )
}
```

### Query Client Configuration Explained

| Option | Value | Purpose |
|--------|-------|---------|
| `staleTime` | 5 minutes | Data considered fresh; won't refetch |
| `gcTime` | 30 minutes | How long unused data stays in cache |
| `refetchOnWindowFocus` | false | Don't refetch when tab regains focus |
| `retry` | 1 | Retry failed requests once |

### Provider Hierarchy

```
QueryClientProvider (React Query cache)
  └── AuthProvider (authentication state)
       └── Router (URL routing)
            └── Routes (page components)
```

**Why This Order**:
- React Query available to all components
- Auth context available to all routes
- Router handles URL changes

---

## 4. Configuration

### File: `src/config/config.js`

```javascript
export const API_BASE_URL = import.meta.env.VITE_API_URL || '/api';
```

**Purpose**: Central API URL configuration

**Why Environment Variable**: Different URLs for dev/staging/production

### File: `vite.config.js`

```javascript
export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000,
    proxy: {
      '/api': {
        target: 'http://localhost:8000',
        changeOrigin: true,
      },
    },
  },
})
```

**Proxy Configuration**: Routes `/api/*` to backend during development

---

## 5. Services (API Layer)

### 5.1 Stock API Service

#### File: `src/services/api.js`

```javascript
import axios from 'axios';

const API_BASE_URL = '/api';

export const stockAPI = {
  getQuote: async (symbol) => {
    const response = await axios.get(`${API_BASE_URL}/stocks/quote/${symbol}`);
    return response.data;
  },
  
  searchSymbol: async (keywords) => {
    const response = await axios.get(`${API_BASE_URL}/stocks/search`, {
      params: { keywords }
    });
    return response.data;
  },
  
  getMarketMovers: async () => {
    const response = await axios.get(`${API_BASE_URL}/stocks/market-movers`);
    return response.data;
  },
};
```

**Purpose**: Encapsulate all stock-related API calls

#### Function: `getQuote(symbol)`

```javascript
getQuote: async (symbol) => {
  const response = await axios.get(`${API_BASE_URL}/stocks/quote/${symbol}`);
  return response.data;
}
```

**Input**: Stock symbol (e.g., "AAPL")
**Output**: Quote data object
**API Endpoint**: `GET /api/stocks/quote/{symbol}`

#### Function: `searchSymbol(keywords)`

**Purpose**: Search stocks by name or symbol
**API Endpoint**: `GET /api/stocks/search?keywords={query}`

#### Function: `getMarketMovers()`

**Purpose**: Get top gainers, losers, most active
**API Endpoint**: `GET /api/stocks/market-movers`

---

### 5.2 News API Service

```javascript
export const newsAPI = {
  analyzeNews: async (query) => {
    const response = await axios.get(`${API_BASE_URL}/ai/analyze-news`, {
      params: { query }
    });
    return response.data;
  },
  
  getMarketImpact: async (limit = 10) => {
    const response = await axios.get(`${API_BASE_URL}/ai/market-impact`, {
      params: { limit }
    });
    return response.data;
  }
};
```

#### Function: `analyzeNews(query)`

**Purpose**: Get AI-powered news analysis
**API Endpoint**: `GET /api/ai/analyze-news?query={query}`

#### Function: `getMarketImpact(limit)`

**Purpose**: Get structured market-impacting news
**API Endpoint**: `GET /api/ai/market-impact?limit={n}`

---

## 6. Custom Hooks

### 6.1 useStocks Hook

#### File: `src/hooks/useStocks.js`

**Purpose**: React Query hooks for stock data with caching

#### API Functions (Internal)

```javascript
const fetchStockQuote = async (symbol) => {
  const response = await axios.get(`${API_BASE_URL}/stocks/quote/${symbol}`);
  return response.data;
};

const fetchMultipleQuotes = async (symbols) => {
  const promises = symbols.map(symbol => 
    fetchStockQuote(symbol).catch(err => ({ symbol, error: err.message }))
  );
  return Promise.all(promises);
};
```

**`fetchMultipleQuotes`**: Fetches quotes in parallel, catches individual errors

---

#### Hook: `useStockQuote(symbol)`

```javascript
export function useStockQuote(symbol) {
  return useQuery({
    queryKey: ['stockQuote', symbol],
    queryFn: () => fetchStockQuote(symbol),
    enabled: !!symbol,
    staleTime: 30000,
    refetchInterval: 30000,
  });
}
```

**Purpose**: Fetch single stock quote with auto-refresh

**Configuration Explained:**

| Option | Value | Purpose |
|--------|-------|---------|
| `queryKey` | `['stockQuote', symbol]` | Unique cache key |
| `queryFn` | fetch function | How to get data |
| `enabled` | `!!symbol` | Only run if symbol exists |
| `staleTime` | 30000 (30s) | Data fresh for 30 seconds |
| `refetchInterval` | 30000 | Auto-refresh every 30 seconds |

**Returns:**
```javascript
{
  data,        // Quote data
  isLoading,   // Boolean
  isError,     // Boolean
  error,       // Error object
  refetch,     // Function to manually refetch
}
```

---

#### Hook: `useWatchlist(symbols)`

```javascript
export function useWatchlist(symbols) {
  return useQuery({
    queryKey: ['watchlist', symbols],
    queryFn: () => fetchMultipleQuotes(symbols),
    enabled: symbols.length > 0,
    staleTime: 30000,
    refetchInterval: 30000,
  });
}
```

**Purpose**: Fetch multiple stock quotes for watchlist

**Input**: Array of symbols `['AAPL', 'GOOGL', 'MSFT']`
**Output**: Array of quote objects (or errors)

---

#### Hook: `useIntradayData(symbol, interval)`

```javascript
export function useIntradayData(symbol, interval = '5min') {
  return useQuery({
    queryKey: ['intraday', symbol, interval],
    queryFn: () => fetchIntraday({ symbol, interval }),
    enabled: !!symbol,
    staleTime: 60000,
  });
}
```

**Purpose**: Fetch intraday price data for charts
**staleTime**: 1 minute (chart data doesn't need real-time updates)

---

#### Hook: `useStockOverview(symbol)`

```javascript
export function useStockOverview(symbol) {
  return useQuery({
    queryKey: ['stockOverview', symbol],
    queryFn: () => fetchStockOverview(symbol),
    enabled: !!symbol,
    staleTime: 300000,
  });
}
```

**Purpose**: Fetch company profile/overview
**staleTime**: 5 minutes (company info rarely changes)

---

#### Hook: `useMarketMovers()`

```javascript
export function useMarketMovers() {
  return useQuery({
    queryKey: ['marketMovers'],
    queryFn: fetchMarketMovers,
    staleTime: 60000,
    refetchInterval: 60000,
  });
}
```

**Purpose**: Fetch market gainers, losers, most active
**Refresh**: Every minute

---

#### Hook: `useStockSearch(keywords)`

```javascript
export function useStockSearch(keywords) {
  return useQuery({
    queryKey: ['stockSearch', keywords],
    queryFn: () => searchStocks(keywords),
    enabled: keywords.length >= 2,
    staleTime: 300000,
  });
}
```

**Purpose**: Search stocks by keyword
**enabled**: Only search if 2+ characters (avoid API spam)

---

#### Hook: `useStockDetail(symbol, interval)`

```javascript
export function useStockDetail(symbol, interval = '5min') {
  const quote = useStockQuote(symbol);
  const intraday = useIntradayData(symbol, interval);
  const overview = useStockOverview(symbol);

  return {
    quote: quote.data,
    intraday: intraday.data,
    overview: overview.data,
    isLoading: quote.isLoading || intraday.isLoading || overview.isLoading,
    isError: quote.isError || intraday.isError || overview.isError,
    error: quote.error || intraday.error || overview.error,
    refetch: () => {
      quote.refetch();
      intraday.refetch();
      overview.refetch();
    }
  };
}
```

**Purpose**: Composite hook combining all data for stock detail page

**Why Composite Hook**: 
- Encapsulates multiple queries
- Provides unified loading/error state
- Single refetch function

---

### 6.2 useNews Hook

#### File: `src/hooks/useNews.js`

#### Hook: `useMarketImpactNews(limit, options)`

```javascript
export function useMarketImpactNews(limit = 10, options = {}) {
  return useQuery({
    queryKey: ['marketImpactNews', limit],
    queryFn: () => fetchMarketImpactNews(limit),
    staleTime: 300000,
    refetchInterval: 300000,
    ...options,
  });
}
```

**Purpose**: Fetch AI-analyzed market impact news
**Refresh**: Every 5 minutes

---

#### Hook: `useNewsAnalysis()`

```javascript
export function useNewsAnalysis() {
  const queryClient = useQueryClient();

  const mutation = useMutation({
    mutationFn: analyzeNews,
    onSuccess: (data, variables) => {
      queryClient.setQueryData(['newsAnalysis', variables], data);
    },
  });

  return {
    analyze: mutation.mutate,
    analyzeAsync: mutation.mutateAsync,
    data: mutation.data,
    isLoading: mutation.isPending,
    isError: mutation.isError,
    error: mutation.error,
    reset: mutation.reset,
  };
}
```

**Purpose**: User-triggered news analysis

**Why useMutation Instead of useQuery**:
- User explicitly triggers analysis
- Not automatic on mount
- Mutation pattern for user actions

**Returns:**

| Property | Type | Purpose |
|----------|------|---------|
| `analyze` | function | Trigger analysis (fire-and-forget) |
| `analyzeAsync` | function | Trigger analysis (returns promise) |
| `data` | object | Analysis result |
| `isLoading` | boolean | Loading state |
| `reset` | function | Clear state |

---

## 7. Context (Global State)

### 7.1 AuthContext

#### File: `src/context/AuthContext.jsx`

```javascript
import { createContext, useContext, useState, useEffect } from 'react';
import axios from 'axios';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [token, setToken] = useState(localStorage.getItem('token'));
  const [loading, setLoading] = useState(true);
```

**Purpose**: Global authentication state management

#### Token Management Effect

```javascript
useEffect(() => {
  if (token) {
    axios.defaults.headers.common['Authorization'] = `Bearer ${token}`;
  } else {
    delete axios.defaults.headers.common['Authorization'];
  }
}, [token]);
```

**Purpose**: Set axios default header when token changes
**Why**: All subsequent requests automatically include auth header

#### User Fetch Effect

```javascript
useEffect(() => {
  const fetchUser = async () => {
    if (token) {
      try {
        const response = await axios.get(`${API_BASE_URL}/auth/me`);
        setUser(response.data);
      } catch (error) {
        logout();  // Invalid token
      }
    }
    setLoading(false);
  };
  fetchUser();
}, [token]);
```

**Purpose**: Fetch user data on mount if token exists
**Error Handling**: Clears invalid token

---

#### Function: `login(username, password)`

```javascript
const login = async (username, password) => {
  try {
    const response = await axios.post(`${API_BASE_URL}/auth/login`, {
      username,
      password,
    });

    const { token: newToken, user: userData } = response.data;
    
    setToken(newToken);
    setUser(userData);
    localStorage.setItem('token', newToken);
    axios.defaults.headers.common['Authorization'] = `Bearer ${newToken}`;

    return { success: true };
  } catch (error) {
    return {
      success: false,
      error: error.response?.data?.detail || 'Login failed',
    };
  }
};
```

**Purpose**: Authenticate user

**Process:**
1. POST credentials to backend
2. Extract token and user from response
3. Update state
4. Store token in localStorage
5. Set axios default header
6. Return success/error

**Why localStorage**: Persist auth across page refreshes

---

#### Function: `signup(userData)`

```javascript
const signup = async (userData) => {
  try {
    await axios.post(`${API_BASE_URL}/users/signup`, userData);
    return { success: true };
  } catch (error) {
    return {
      success: false,
      error: error.response?.data?.detail || 'Signup failed',
    };
  }
};
```

**Purpose**: Register new user
**Note**: Does NOT auto-login (user must verify email first)

---

#### Function: `logout()`

```javascript
const logout = () => {
  setToken(null);
  setUser(null);
  localStorage.removeItem('token');
  delete axios.defaults.headers.common['Authorization'];
};
```

**Purpose**: Clear auth state

---

#### Hook: `useAuth()`

```javascript
export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
};
```

**Purpose**: Access auth context in components

**Returns:**
```javascript
{
  user,           // User object or null
  token,          // JWT string or null
  loading,        // Boolean
  login,          // Function
  signup,         // Function
  logout,         // Function
  isAuthenticated // Boolean (!!token)
}
```

---

## 8. Components

### 8.1 Layout Component

#### File: `src/components/Layout.jsx`

```jsx
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export default function Layout({ children }) {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const location = useLocation();
  const navigate = useNavigate();
  const { isAuthenticated, user, logout } = useAuth();
```

**Purpose**: Main application layout with header and sidebar

#### Navigation Configuration

```javascript
const navigation = [
  { name: 'Dashboard', href: '/', icon: BarChart3 },
  { name: 'News Analysis', href: '/news', icon: Newspaper },
];

const isActive = (path) => location.pathname === path;
```

**Purpose**: Define navigation items with icons

#### Logout Handler

```javascript
const handleLogout = () => {
  logout();
  navigate('/login');
};
```

**Purpose**: Logout and redirect to login page

#### Structure

```jsx
<div className="min-h-screen bg-background">
  {/* Header */}
  <header>
    <Logo />
    <UserMenu or LoginButton />
  </header>

  <div className="flex">
    {/* Sidebar */}
    <aside>
      <Navigation />
    </aside>

    {/* Main Content */}
    <main>
      {children}  {/* Page content */}
    </main>
  </div>

  {/* Mobile Overlay */}
  {sidebarOpen && <Overlay />}
</div>
```

---

### 8.2 StockCard Component

#### File: `src/components/StockCard.jsx`

```jsx
export default function StockCard({ symbol, data, onClick }) {
  const quote = data?.data?.['Global Quote'] || {};
  const price = parseFloat(quote['05. price'] || 0);
  const change = parseFloat(quote['09. change'] || 0);
  const changePercent = quote['10. change percent'] || '0%';
  const isPositive = change >= 0;
```

**Purpose**: Display stock quote card in watchlist

**Props:**

| Prop | Type | Purpose |
|------|------|---------|
| `symbol` | string | Stock ticker symbol |
| `data` | object | Quote data from API |
| `onClick` | function | Navigate to detail page |

#### Data Extraction

```javascript
const quote = data?.data?.['Global Quote'] || {};
const price = parseFloat(quote['05. price'] || 0);
const change = parseFloat(quote['09. change'] || 0);
const isPositive = change >= 0;
```

**Why Optional Chaining**: Data may be loading or missing

#### Visual Indicators

```jsx
<div className={`... ${isPositive ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'}`}>
  {isPositive ? <TrendingUp /> : <TrendingDown />}
  {changePercent}
</div>
```

**Purpose**: Color-coded price change indicator

---

### 8.3 StockSearch Component

#### File: `src/components/StockSearch.jsx`

```jsx
export default function StockSearch({ onSelect }) {
  const [query, setQuery] = useState('');
  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(false);
  const [showResults, setShowResults] = useState(false);
```

**Purpose**: Search and select stocks to add to watchlist

**Props:**

| Prop | Type | Purpose |
|------|------|---------|
| `onSelect` | function | Callback when stock selected |

#### Debounced Search Effect

```javascript
useEffect(() => {
  if (query.length < 2) {
    setResults([]);
    setShowResults(false);
    return;
  }

  const timer = setTimeout(async () => {
    setLoading(true);
    try {
      const data = await stockAPI.searchSymbol(query);
      setResults(data.results || data.quotes || []);
      setShowResults(true);
    } catch (error) {
      setResults([]);
    } finally {
      setLoading(false);
    }
  }, 500);  // 500ms debounce

  return () => clearTimeout(timer);  // Cleanup
}, [query]);
```

**Purpose**: Search stocks with debounce

**Why Debounce**: Avoid API call on every keystroke

**Process:**
1. Wait for 2+ characters
2. Debounce 500ms
3. Make API call
4. Display results

#### Selection Handler

```javascript
const handleSelect = (symbol) => {
  onSelect(symbol);
  setQuery('');
  setShowResults(false);
  setResults([]);
};
```

**Purpose**: Select stock and reset search

---

### 8.4 StockChart Component

#### File: `src/components/StockChart.jsx`

```jsx
import { LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer } from 'recharts';

export default function StockChart({ data, symbol }) {
  // Transform data for Recharts
  const chartData = transformData(data);
  
  return (
    <ResponsiveContainer width="100%" height={300}>
      <LineChart data={chartData}>
        <XAxis dataKey="time" />
        <YAxis domain={['auto', 'auto']} />
        <Tooltip />
        <Line type="monotone" dataKey="price" stroke="#3b82f6" />
      </LineChart>
    </ResponsiveContainer>
  );
}
```

**Purpose**: Display stock price chart

**Recharts Components:**

| Component | Purpose |
|-----------|---------|
| `ResponsiveContainer` | Responsive sizing |
| `LineChart` | Chart container |
| `XAxis` | Time axis |
| `YAxis` | Price axis |
| `Tooltip` | Hover data display |
| `Line` | Price line |

---

## 9. Pages

### 9.1 Dashboard Page

#### File: `src/pages/Dashboard.jsx`

```jsx
export default function Dashboard() {
  const navigate = useNavigate();
  const [watchlist, setWatchlist] = useState(['AAPL', 'GOOGL', 'MSFT', 'TSLA', 'AMZN']);

  const { data: stockData = [], isLoading, isError, refetch: refetchStocks } = useWatchlist(watchlist);
  const { data: marketMovers, isLoading: loadingMovers, refetch: refetchMovers } = useMarketMovers();
```

**Purpose**: Main dashboard with watchlist and market overview

#### State

```javascript
const [watchlist, setWatchlist] = useState(['AAPL', 'GOOGL', 'MSFT', 'TSLA', 'AMZN']);
```

**Purpose**: User's watchlist (local state for now)

#### Handlers

```javascript
const handleAddStock = (symbol) => {
  if (!watchlist.includes(symbol)) {
    setWatchlist([...watchlist, symbol]);
  }
};

const handleRemoveStock = (symbol) => {
  setWatchlist(watchlist.filter(s => s !== symbol));
};

const handleRefresh = () => {
  refetchStocks();
  refetchMovers();
};
```

#### Data Transformation

```javascript
const stockDataMap = {};
stockData.forEach((item, index) => {
  if (!item.error) {
    stockDataMap[watchlist[index]] = item;
  }
});
```

**Purpose**: Convert array to object for O(1) lookup by symbol

#### Sections

1. **Header**: Title, search, refresh button
2. **Market Movers**: 3-column grid (gainers, losers, active)
3. **Watchlist**: Grid of StockCard components

---

### 9.2 StockDetail Page

#### File: `src/pages/StockDetail.jsx`

```jsx
export default function StockDetail() {
  const { symbol } = useParams();
  const [interval, setInterval] = useState('5min');
  
  const { quote, intraday, overview, isLoading, isError, refetch } = useStockDetail(symbol, interval);
```

**Purpose**: Detailed view for single stock

#### URL Parameter

```javascript
const { symbol } = useParams();
```

**Gets**: Symbol from URL (e.g., `/stock/AAPL` → symbol = "AAPL")

#### Sections

1. **Header**: Symbol, name, price, change
2. **Chart**: Interactive price chart with interval selector
3. **Overview**: Company information
4. **Key Stats**: High, low, volume, etc.

---

### 9.3 NewsAnalysis Page

#### File: `src/pages/NewsAnalysis.jsx`

```jsx
export default function NewsAnalysis() {
  const [query, setQuery] = useState('');
  const { data: marketImpact, isLoading: loadingImpact } = useMarketImpactNews(10);
  const { analyze, data: analysisResult, isLoading: analyzing, reset } = useNewsAnalysis();
```

**Purpose**: AI-powered news analysis interface

#### Analysis Handler

```javascript
const handleAnalyze = () => {
  if (query.trim()) {
    analyze(query);
  }
};
```

**Triggers**: AI analysis mutation

#### Sections

1. **Search**: Input for custom query
2. **Analysis Result**: AI-generated analysis
3. **Market Impact**: Pre-analyzed impactful news

---

### 9.4 Login Page

#### File: `src/pages/Login.jsx`

```jsx
export default function Login() {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const { login } = useAuth();
  const navigate = useNavigate();
```

**Purpose**: User login form

#### Submit Handler

```javascript
const handleSubmit = async (e) => {
  e.preventDefault();
  setError('');
  setLoading(true);

  const result = await login(username, password);

  if (result.success) {
    navigate('/');
  } else {
    setError(result.error);
  }

  setLoading(false);
};
```

**Process:**
1. Prevent form default
2. Clear previous error
3. Call login from AuthContext
4. Navigate on success or display error

#### Form Structure

```jsx
<form onSubmit={handleSubmit}>
  {error && <ErrorAlert />}
  <UsernameInput />
  <PasswordInput />
  <SubmitButton loading={loading} />
</form>
```

---

### 9.5 Signup Page

#### File: `src/pages/Signup.jsx`

**Purpose**: User registration form

**Fields:**
- Username
- First name
- Last name
- Email
- Password
- Confirm password

**On Success**: Navigate to email verification page (not auto-login)

---

### 9.6 Email Verification Page

#### File: `src/pages/EmailVerification.jsx`

```jsx
export default function EmailVerification() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token');
  const [status, setStatus] = useState('verifying');
```

**Purpose**: Verify email using token from URL

**Process:**
1. Extract token from URL query parameter
2. Call verification API
3. Display success/error

---

## 10. Data Flow Architecture

### Stock Data Flow

```
Dashboard Page
      ↓
useWatchlist(['AAPL', 'GOOGL'])
      ↓
React Query Cache Check
      ↓ (cache miss or stale)
fetchMultipleQuotes()
      ↓
Promise.all([
  axios.get('/api/stocks/quote/AAPL'),
  axios.get('/api/stocks/quote/GOOGL')
])
      ↓
Backend Processing
      ↓
Response Data
      ↓
Cache Update
      ↓
Component Re-render with Data
```

### Authentication Flow

```
Login Page
      ↓
handleSubmit(username, password)
      ↓
AuthContext.login()
      ↓
axios.post('/api/auth/login')
      ↓
Backend: Validate credentials
      ↓
Response: { token, user }
      ↓
setToken() + setUser()
      ↓
localStorage.setItem('token')
      ↓
axios.defaults.headers['Authorization'] = 'Bearer ...'
      ↓
navigate('/')
```

---

## 11. State Management

### State Types in the Application

| State Type | Tool | Purpose | Example |
|------------|------|---------|---------|
| Server State | React Query | Data from API | Stock quotes, news |
| Auth State | Context | User session | Token, user info |
| UI State | useState | Component state | Modal open, form values |
| URL State | React Router | Navigation | Current page, stock symbol |

### React Query vs useState

**Use React Query when:**
- Data comes from API
- Data should be cached
- Multiple components need same data
- Background refetching needed

**Use useState when:**
- Local component state
- Form inputs
- UI toggles

---

## 12. Styling System

### Tailwind CSS Classes

#### Layout

```css
/* Flexbox */
flex items-center justify-between gap-4

/* Grid */
grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6

/* Spacing */
p-4 px-6 py-2 m-4 space-y-4
```

#### Components

```css
/* Card */
.card {
  @apply bg-card text-card-foreground rounded-lg border shadow-sm p-6;
}

/* Button */
.btn {
  @apply inline-flex items-center justify-center rounded-md text-sm font-medium;
}

.btn-primary {
  @apply bg-primary text-primary-foreground hover:bg-primary/90;
}
```

#### Responsive Design

```css
/* Mobile-first */
grid-cols-1         /* Mobile: 1 column */
md:grid-cols-2      /* Tablet: 2 columns */
lg:grid-cols-3      /* Desktop: 3 columns */

/* Hidden on mobile */
hidden sm:inline-block
```

---

## 13. API Request Flow

### Complete Request Lifecycle

```
1. User Action (e.g., load Dashboard)
   ↓
2. useWatchlist(['AAPL', 'GOOGL']) called
   ↓
3. React Query checks cache
   - If fresh: Return cached data
   - If stale/missing: Continue to fetch
   ↓
4. fetchMultipleQuotes() called
   ↓
5. axios.get('/api/stocks/quote/AAPL')
   ↓
6. Vite proxy rewrites to http://localhost:8000/api/stocks/quote/AAPL
   ↓
7. FastAPI receives request
   ↓
8. stocks.router.get_quote('AAPL') handler
   ↓
9. YahooFinanceService.get_quote('AAPL')
   ↓
10. RapidAPI request (or mock data fallback)
    ↓
11. Transform response to standard format
    ↓
12. JSON response to frontend
    ↓
13. React Query updates cache
    ↓
14. Component re-renders with new data
```

### Error Handling Flow

```
API Error
   ↓
axios catches error
   ↓
React Query marks query as error
   ↓
Component receives { isError: true, error: {...} }
   ↓
Render error UI or retry button
```

---

**Document Version:** 1.0  
**Last Updated:** December 2024

