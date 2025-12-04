# Claude Agent SDK - Complete Documentation

## For Developers with MERN Background (No Python Required)

This documentation explains how the Claude AI Agent is configured and used in Wise Trade. If you know MERN (MongoDB, Express, React, Node.js), you'll find many familiar concepts here - just different syntax.

---

## Table of Contents

1. [Overview: What is an AI Agent?](#1-overview-what-is-an-ai-agent)
2. [Architecture Diagram](#2-architecture-diagram)
3. [Configuration Layer (config.py)](#3-configuration-layer-configpy)
4. [Claude AI Wrapper (claudeAI.py)](#4-claude-ai-wrapper-claudeaipy)
5. [Tool Definitions (The Agent's Skills)](#5-tool-definitions-the-agents-skills)
6. [Tool Executor (Running the Skills)](#6-tool-executor-running-the-skills)
7. [API Agent (Business Logic)](#7-api-agent-business-logic)
8. [Router/Controller (API Endpoints)](#8-routercontroller-api-endpoints)
9. [Complete Flow: From Request to Response](#9-complete-flow-from-request-to-response)
10. [MERN vs Python Comparison](#10-mern-vs-python-comparison)

---

## 1. Overview: What is an AI Agent?

### Simple Explanation

Think of Claude as a **smart assistant** that can:
1. **Read** your question ("What's happening in tech stocks?")
2. **Decide** which tools to use (fetch news about tech stocks)
3. **Execute** those tools (call the News API)
4. **Analyze** the results (understand what the news means)
5. **Respond** with insights (tell you what matters and why)

### Agent vs Regular AI

| Regular AI (ChatGPT-style) | AI Agent |
|---------------------------|----------|
| Only answers from its training | Can use external tools/APIs |
| Can't access real-time data | Fetches live data |
| You provide all context | It decides what info it needs |
| One input → One output | Loop until task is complete |

### MERN Analogy

Think of the agent like an **Express middleware chain** that keeps running until the job is done:

```javascript
// MERN middleware chain (conceptual)
app.use(receiveRequest);        // Get user query
app.use(decideWhatToDo);        // AI decides which tools
app.use(executeTools);          // Call external APIs
app.use(analyzeResults);        // Process the data
app.use(checkIfDone);           // Loop or finish
app.use(sendResponse);          // Return to user
```

---

## 2. Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              WISE TRADE AI FLOW                             │
└─────────────────────────────────────────────────────────────────────────────┘

  FRONTEND (React)                    BACKEND (Python/FastAPI)
  ─────────────────                   ───────────────────────────────────────

  ┌─────────────┐                     ┌─────────────────────────────────────┐
  │   User UI   │ ─── HTTP Request ──▶│  Router (ai.py)                     │
  │  (React)    │                     │  └─ /api/ai/analyze-news            │
  └─────────────┘                     └──────────────┬──────────────────────┘
                                                     │
                                                     ▼
                                      ┌─────────────────────────────────────┐
                                      │  API Agent (api_agent.py)           │
                                      │  └─ analyze_market_news(query)      │
                                      └──────────────┬──────────────────────┘
                                                     │
                                                     ▼
                                      ┌─────────────────────────────────────┐
                                      │  Claude AI Wrapper (claudeAI.py)    │
                                      │  └─ run_agent(...)                  │
                                      └──────────────┬──────────────────────┘
                                                     │
                          ┌──────────────────────────┼───────────────────────┐
                          │                          │                       │
                          ▼                          ▼                       ▼
              ┌──────────────────┐    ┌──────────────────┐    ┌──────────────────┐
              │ Tool: Fetch      │    │ Tool: Search     │    │ Tool: Stock      │
              │ Headlines        │    │ News             │    │ News             │
              └────────┬─────────┘    └────────┬─────────┘    └────────┬─────────┘
                       │                       │                       │
                       └───────────────────────┴───────────────────────┘
                                               │
                                               ▼
                                      ┌─────────────────────────────────────┐
                                      │  News Service (news_service.py)     │
                                      │  └─ fetch_top_headlines()           │
                                      │  └─ fetch_financial_news()          │
                                      └──────────────┬──────────────────────┘
                                                     │
                                                     ▼
                                      ┌─────────────────────────────────────┐
                                      │  External APIs                      │
                                      │  └─ NewsAPI.org                     │
                                      └─────────────────────────────────────┘
```

---

## 3. Configuration Layer (config.py)

### File: `wise-Trade/app/core/config.py`

This is like your `.env` handler in Node.js. It loads environment variables and makes them available throughout the app.

### Python Code Explained

```python
# Python: Loading environment variables
import os
from dotenv import load_dotenv

load_dotenv()  # This reads from .env file (like dotenv in Node.js)

class Config:
    # Claude AI Configuration
    CLAUDE_API_KEY = os.getenv("CLAUDE_API_KEY") or os.getenv("ANTHROPIC_API_KEY")
    CLAUDE_MODEL = os.getenv("CLAUDE_MODEL", "claude-3-5-sonnet-20241022")

settings = Config()  # Create instance to use everywhere
```

### Equivalent in Node.js/Express

```javascript
// Node.js equivalent
require('dotenv').config();

const config = {
    claudeApiKey: process.env.CLAUDE_API_KEY || process.env.ANTHROPIC_API_KEY,
    claudeModel: process.env.CLAUDE_MODEL || 'claude-3-5-sonnet-20241022'
};

module.exports = config;
```

### What Each Setting Does

| Setting | Purpose | Example Value |
|---------|---------|---------------|
| `CLAUDE_API_KEY` | Your Anthropic API key for authentication | `sk-ant-api03-...` |
| `CLAUDE_MODEL` | Which Claude model to use | `claude-3-5-sonnet-20241022` |

### Environment Variables (.env)

```bash
# In your .env file
CLAUDE_API_KEY=sk-ant-api03-your-key-here
CLAUDE_MODEL=claude-3-5-sonnet-20241022
```

---

## 4. Claude AI Wrapper (claudeAI.py)

### File: `wise-Trade/app/core/claudeAI.py`

This is a **class** (like a JavaScript class) that wraps the Anthropic SDK. Think of it as a service class in Express.

### Complete Code with Explanations

```python
from typing import Optional, Dict, Any, List  # Type hints (like TypeScript)
from anthropic import Anthropic                # The official Anthropic SDK
from app.core.config import settings           # Our config (like importing config.js)


class ClaudeAI:
    """
    WHAT THIS CLASS DOES:
    - Initializes connection to Claude API
    - Provides the run_agent() method for agentic behavior
    
    MERN EQUIVALENT:
    This is like a Service class in Express:
    
    class ClaudeService {
        constructor() {
            this.client = new Anthropic({ apiKey: config.claudeApiKey });
        }
    }
    """
    
    def __init__(self):
        """
        Constructor - runs when you create a new ClaudeAI instance.
        
        Python:  obj = ClaudeAI()        ← this triggers __init__
        JS:      obj = new ClaudeAI()    ← this triggers constructor()
        """
        self.api_key = settings.CLAUDE_API_KEY      # Get API key from config
        self.model = settings.CLAUDE_MODEL          # Get model name from config
        self.client = Anthropic(api_key=self.api_key)  # Create SDK client
    
    def get_api_key(self) -> str:
        """Getter method - returns the API key"""
        return self.api_key
    
    def get_model(self) -> str:
        """Getter method - returns the model name"""
        return self.model
    
    def run_agent(
        self,
        user_message: str,              # The user's question
        tools: List[Dict[str, Any]],    # List of available tools
        tool_executor: callable,        # Function to execute tools
        system: Optional[str] = None,   # System prompt (persona)
        max_iterations: int = 10,       # Max loop iterations
        temperature: float = 0.7,       # Creativity (0-1)
        max_tokens: int = 4096,         # Max response length
        timeout: int = 60               # Timeout in seconds
    ) -> str:
        """
        THE AGENT LOOP - This is where the magic happens!
        
        This method implements the "agentic" behavior:
        1. Send message to Claude
        2. Claude might request to use a tool
        3. We execute the tool
        4. Send tool results back to Claude
        5. Repeat until Claude gives a final answer
        
        MERN EQUIVALENT (conceptual):
        
        async function runAgent(userMessage, tools, executeTools) {
            let messages = [{ role: 'user', content: userMessage }];
            
            while (notDone && iteration < maxIterations) {
                const response = await anthropic.messages.create({...});
                
                if (response.wantsToUseTool) {
                    const result = executeTools(response.toolName, response.toolInput);
                    messages.push({ role: 'user', content: result });
                } else {
                    return response.text;
                }
            }
        }
        """
        
        # Initialize conversation with user's message
        messages = [{"role": "user", "content": user_message}]
        iteration = 0
        
        # THE AGENT LOOP
        while iteration < max_iterations:
            try:
                # Step 1: Send current conversation to Claude
                response = self.client.messages.create(
                    model=self.model,
                    max_tokens=max_tokens,
                    temperature=temperature,
                    messages=messages,
                    tools=tools if tools else None,
                    system=system
                )
                
                # Step 2: Process Claude's response
                assistant_message = {"role": "assistant", "content": []}
                tool_results = []
                
                # Loop through each part of Claude's response
                for content_block in response.content:
                    
                    # If it's text, add it to the message
                    if content_block.type == "text":
                        assistant_message["content"].append({
                            "type": "text", 
                            "text": content_block.text
                        })
                    
                    # If Claude wants to use a tool
                    elif content_block.type == "tool_use":
                        # Add tool request to message
                        assistant_message["content"].append({
                            "type": "tool_use",
                            "id": content_block.id,
                            "name": content_block.name,
                            "input": content_block.input
                        })
                        
                        # Step 3: Execute the tool
                        try:
                            tool_result = tool_executor(
                                content_block.name,   # Tool name
                                content_block.input   # Tool parameters
                            )
                            tool_results.append({
                                "type": "tool_result",
                                "tool_use_id": content_block.id,
                                "content": tool_result
                            })
                        except Exception as e:
                            # If tool fails, send error back
                            tool_results.append({
                                "type": "tool_result",
                                "tool_use_id": content_block.id,
                                "content": f"Error executing tool: {str(e)}"
                            })
                
                # Add assistant's message to conversation
                messages.append(assistant_message)
                
                # Step 4: Check if we're done
                if not tool_results:
                    # No tools used = Claude is done, return the text
                    final_text = ""
                    for content in assistant_message["content"]:
                        if content.get("type") == "text":
                            final_text += content.get("text", "")
                    return final_text if final_text else "Agent completed."
                
                # Step 5: Send tool results back to Claude
                messages.append({"role": "user", "content": tool_results})
                iteration += 1
                
            except Exception as e:
                raise Exception(f"Agent iteration failed: {str(e)}")
        
        # Max iterations reached
        return "Agent reached maximum iterations."
```

### Node.js Equivalent

```javascript
const Anthropic = require('@anthropic-ai/sdk');
const config = require('./config');

class ClaudeAI {
    constructor() {
        this.apiKey = config.claudeApiKey;
        this.model = config.claudeModel;
        this.client = new Anthropic({ apiKey: this.apiKey });
    }

    async runAgent(userMessage, tools, executeTools, options = {}) {
        const {
            system = null,
            maxIterations = 10,
            temperature = 0.7,
            maxTokens = 4096
        } = options;

        let messages = [{ role: 'user', content: userMessage }];
        let iteration = 0;

        while (iteration < maxIterations) {
            const response = await this.client.messages.create({
                model: this.model,
                max_tokens: maxTokens,
                temperature,
                messages,
                tools: tools || undefined,
                system
            });

            const assistantMessage = { role: 'assistant', content: [] };
            const toolResults = [];

            for (const block of response.content) {
                if (block.type === 'text') {
                    assistantMessage.content.push({ type: 'text', text: block.text });
                } else if (block.type === 'tool_use') {
                    assistantMessage.content.push({
                        type: 'tool_use',
                        id: block.id,
                        name: block.name,
                        input: block.input
                    });

                    try {
                        const result = await executeTools(block.name, block.input);
                        toolResults.push({
                            type: 'tool_result',
                            tool_use_id: block.id,
                            content: result
                        });
                    } catch (error) {
                        toolResults.push({
                            type: 'tool_result',
                            tool_use_id: block.id,
                            content: `Error: ${error.message}`
                        });
                    }
                }
            }

            messages.push(assistantMessage);

            if (toolResults.length === 0) {
                return assistantMessage.content
                    .filter(c => c.type === 'text')
                    .map(c => c.text)
                    .join('');
            }

            messages.push({ role: 'user', content: toolResults });
            iteration++;
        }

        return 'Max iterations reached.';
    }
}

module.exports = ClaudeAI;
```

---

## 5. Tool Definitions (The Agent's Skills)

### File: `wise-Trade/app/LLM/api_agent.py` (function: `get_claude_tools`)

Tools are like **API endpoints that Claude can call**. You define them using a JSON schema (similar to Swagger/OpenAPI).

### Python Code

```python
def get_claude_tools() -> List[Dict[str, Any]]:
    """
    Returns a list of tools (skills) that Claude can use.
    
    Each tool has:
    - name: Unique identifier
    - description: What the tool does (helps Claude decide when to use it)
    - input_schema: JSON Schema defining the parameters
    
    MERN EQUIVALENT:
    This is like defining API routes with validation:
    
    const tools = [
        {
            path: '/fetch-headlines',
            method: 'POST',
            schema: Joi.object({ category: Joi.string().valid('business', 'tech') })
        }
    ];
    """
    return [
        {
            # Tool 1: Fetch top headlines
            "name": "fetch_top_financial_headlines",
            "description": "Fetch top financial/business headlines that could affect the stock market.",
            "input_schema": {
                "type": "object",
                "properties": {
                    "category": {
                        "type": "string",
                        "description": "Category of news",
                        "enum": ["business", "technology", "general"]
                    },
                    "page_size": {
                        "type": "integer",
                        "description": "Number of articles to fetch",
                        "minimum": 1,
                        "maximum": 100
                    }
                }
                # Note: No "required" field = all params are optional
            }
        },
        {
            # Tool 2: Search news by keywords
            "name": "search_financial_news",
            "description": "Search for financial news articles based on keywords or topics.",
            "input_schema": {
                "type": "object",
                "properties": {
                    "query": {
                        "type": "string",
                        "description": "Search keywords"
                    },
                    "page_size": {
                        "type": "integer",
                        "description": "Number of articles to fetch",
                        "minimum": 1,
                        "maximum": 100
                    }
                },
                "required": ["query"]  # This param is mandatory
            }
        },
        {
            # Tool 3: Fetch stock-specific news
            "name": "fetch_stock_news",
            "description": "Fetch news articles specific to a stock ticker symbol.",
            "input_schema": {
                "type": "object",
                "properties": {
                    "symbol": {
                        "type": "string",
                        "description": "Stock ticker symbol"
                    },
                    "page_size": {
                        "type": "integer",
                        "description": "Number of articles to fetch",
                        "minimum": 1,
                        "maximum": 100
                    }
                },
                "required": ["symbol"]
            }
        }
    ]
```

### Tool Schema Explained (JSON Schema)

```javascript
// This is the same JSON Schema format used in:
// - OpenAPI/Swagger
// - MongoDB JSON Schema validation
// - Joi (Node.js)
// - React JSON Schema Form

{
    "type": "object",              // The input is an object
    "properties": {                // Define each property
        "category": {
            "type": "string",
            "enum": ["business", "technology"]  // Only these values allowed
        },
        "page_size": {
            "type": "integer",
            "minimum": 1,          // Validation: min value
            "maximum": 100         // Validation: max value
        }
    },
    "required": ["query"]          // These fields must be provided
}
```

### How Claude Uses Tools

When Claude receives a query like "What's happening with Apple stock?", it:

1. **Reads the tool descriptions**
2. **Decides** `fetch_stock_news` is the best tool
3. **Constructs the input**: `{ "symbol": "AAPL", "page_size": 10 }`
4. **Requests** the tool be executed
5. **Waits** for results
6. **Analyzes** the returned news articles

---

## 6. Tool Executor (Running the Skills)

### File: `wise-Trade/app/LLM/api_agent.py` (function: `execute_tool`)

This function is the **bridge between Claude's requests and actual API calls**. It's like a router/controller that handles tool requests.

### Python Code with Explanations

```python
def execute_tool(tool_name: str, tool_input: Dict[str, Any]) -> str:
    """
    Executes a tool requested by Claude.
    
    Parameters:
    - tool_name: Which tool to run (e.g., "fetch_top_financial_headlines")
    - tool_input: Parameters for the tool (e.g., {"category": "business"})
    
    Returns:
    - JSON string with results
    
    MERN EQUIVALENT:
    This is like a switch-case controller:
    
    function executeRoute(routeName, params) {
        switch (routeName) {
            case 'fetchHeadlines':
                return await newsService.getHeadlines(params);
            case 'searchNews':
                return await newsService.search(params);
            default:
                throw new Error('Unknown route');
        }
    }
    """
    try:
        # Tool 1: Fetch top headlines
        if tool_name == "fetch_top_financial_headlines":
            # Extract parameters with defaults
            category = tool_input.get("category", "business")  # Default to "business"
            page_size = tool_input.get("page_size", 20)        # Default to 20
            
            # Call the News Service (like calling a service in Express)
            result = news_service.fetch_top_headlines(
                category=category,
                country="us",
                page_size=page_size
            )
            
            # Check for errors
            if "error" in result:
                return json.dumps({"error": result["error"]})
            
            # Extract and format articles
            articles = result.get("articles", [])
            key_info = news_service.extract_key_info(articles)
            
            # Return as JSON string (Claude expects a string)
            return json.dumps({
                "status": "success",
                "total_results": result.get("totalResults", 0),
                "articles": key_info
            }, indent=2)
        
        # Tool 2: Search financial news
        elif tool_name == "search_financial_news":
            query = tool_input.get("query", "")
            page_size = tool_input.get("page_size", 20)
            
            result = news_service.fetch_financial_news(
                query=query,
                page_size=page_size
            )
            
            if "error" in result:
                return json.dumps({"error": result["error"]})
            
            articles = result.get("articles", [])
            key_info = news_service.extract_key_info(articles)
            
            return json.dumps({
                "status": "success",
                "total_results": result.get("totalResults", 0),
                "query": query,
                "articles": key_info
            }, indent=2)
        
        # Tool 3: Fetch stock-specific news
        elif tool_name == "fetch_stock_news":
            symbol = tool_input.get("symbol", "").upper()  # Uppercase the symbol
            page_size = tool_input.get("page_size", 20)
            
            result = news_service.fetch_stock_specific_news(
                symbol=symbol,
                page_size=page_size
            )
            
            if "error" in result:
                return json.dumps({"error": result["error"]})
            
            articles = result.get("articles", [])
            key_info = news_service.extract_key_info(articles)
            
            return json.dumps({
                "status": "success",
                "symbol": symbol,
                "total_results": result.get("totalResults", 0),
                "articles": key_info
            }, indent=2)
        
        # Unknown tool
        else:
            return json.dumps({"error": f"Unknown tool: {tool_name}"})
    
    except Exception as e:
        # Catch any errors and return them as JSON
        return json.dumps({"error": f"Tool execution failed: {str(e)}"})
```

### Node.js Equivalent

```javascript
const newsService = require('./services/newsService');

async function executeTool(toolName, toolInput) {
    try {
        switch (toolName) {
            case 'fetch_top_financial_headlines': {
                const { category = 'business', page_size = 20 } = toolInput;
                const result = await newsService.fetchTopHeadlines({
                    category,
                    country: 'us',
                    pageSize: page_size
                });
                
                if (result.error) {
                    return JSON.stringify({ error: result.error });
                }
                
                return JSON.stringify({
                    status: 'success',
                    total_results: result.totalResults || 0,
                    articles: newsService.extractKeyInfo(result.articles)
                }, null, 2);
            }
            
            case 'search_financial_news': {
                const { query = '', page_size = 20 } = toolInput;
                const result = await newsService.searchNews({ query, pageSize: page_size });
                
                if (result.error) {
                    return JSON.stringify({ error: result.error });
                }
                
                return JSON.stringify({
                    status: 'success',
                    query,
                    total_results: result.totalResults || 0,
                    articles: newsService.extractKeyInfo(result.articles)
                }, null, 2);
            }
            
            case 'fetch_stock_news': {
                const { symbol = '', page_size = 20 } = toolInput;
                const result = await newsService.getStockNews({
                    symbol: symbol.toUpperCase(),
                    pageSize: page_size
                });
                
                if (result.error) {
                    return JSON.stringify({ error: result.error });
                }
                
                return JSON.stringify({
                    status: 'success',
                    symbol: symbol.toUpperCase(),
                    total_results: result.totalResults || 0,
                    articles: newsService.extractKeyInfo(result.articles)
                }, null, 2);
            }
            
            default:
                return JSON.stringify({ error: `Unknown tool: ${toolName}` });
        }
    } catch (error) {
        return JSON.stringify({ error: `Tool execution failed: ${error.message}` });
    }
}

module.exports = executeTool;
```

---

## 7. API Agent (Business Logic)

### File: `wise-Trade/app/LLM/api_agent.py` (class: `APIAgent`)

This is the **main service class** that combines everything together. In MERN terms, it's like a **Service** or **Controller** that orchestrates the AI interactions.

### Python Code with Explanations

```python
# Initialize services at module level (like creating singleton services)
news_service = NewsService()
claude_ai = ClaudeAI()

# Simple in-memory cache (like Node's node-cache or Redis)
_cache = {}
_cache_ttl = {}


class APIAgent:
    """
    The main agent class that orchestrates AI analysis.
    
    MERN EQUIVALENT:
    This is like a Service class in Express:
    
    class NewsAnalysisService {
        constructor() {
            this.claudeAI = new ClaudeAI();
            this.newsService = new NewsService();
        }
        
        async analyzeMarketNews(query) { ... }
        async findMarketImpactNews(limit) { ... }
    }
    """
    
    def __init__(self):
        """Constructor - initializes dependencies"""
        self.claude_ai = ClaudeAI()
        self.news_service = NewsService()
        self.tools = get_claude_tools()  # Get tool definitions
    
    def analyze_market_news(self, query: str) -> str:
        """
        Main method: Analyze market news based on user query.
        
        What it does:
        1. Check cache for previous result
        2. If not cached, run the Claude agent
        3. Cache the result
        4. Return the analysis
        
        Parameters:
        - query: User's question (e.g., "What's happening with tech stocks?")
        
        Returns:
        - String: Markdown-formatted analysis
        """
        
        # Step 1: Check cache (avoids redundant API calls)
        cache_key = f"analyze_{query.lower().strip()}"
        if cache_key in _cache:
            if datetime.now() < _cache_ttl.get(cache_key, datetime.now()):
                return _cache[cache_key]  # Return cached result
        
        # Step 2: Define the system prompt (Claude's "persona")
        system_prompt = """You are an expert financial analyst AI agent. Your role is to:
1. Use available tools to fetch relevant financial news based on user queries
2. Analyze the fetched news to identify market-moving events
3. Provide comprehensive insights in a structured format

IMPORTANT: Format your response using markdown-style structure:
- Use section headers: "### 1. Most Impactful News Items"
- Use numbered items with bold titles: "1. **News Title**"
- Use bullet points for details: "* Why it matters: ..."

Structure your response with these sections:
1. Most Impactful News Items and Why They Matter
2. Which Companies or Sectors Are Affected
3. Potential Market Impact (high/medium/low) and Direction (positive/negative)
4. Actionable Insights for Traders

Be concise and efficient. Complete your analysis quickly."""
        
        try:
            # Step 3: Run the agent
            response = self.claude_ai.run_agent(
                user_message=query,           # User's question
                tools=self.tools,             # Available tools
                tool_executor=execute_tool,   # Function to run tools
                system=system_prompt,         # Claude's persona
                max_iterations=5,             # Max tool use cycles
                temperature=0.7,              # Creativity level
                max_tokens=2048               # Max response length
            )
            
            # Step 4: Validate response
            if not response or len(response.strip()) == 0:
                return "No analysis could be generated. Please try a different query."
            
            # Step 5: Cache the result (expires in 5 minutes)
            _cache[cache_key] = response
            _cache_ttl[cache_key] = datetime.now() + timedelta(minutes=5)
            
            return response
            
        except Exception as e:
            return f"Error during agent analysis: {str(e)[:200]}"
    
    def find_market_impact_news(self, limit: int = 10) -> dict:
        """
        Get structured market impact news.
        
        Returns JSON with ranked news items instead of markdown.
        
        Returns:
        - dict: { "success": True, "news_items": [...] }
        """
        # Check cache first
        cache_key = f"market_impact_{limit}"
        if cache_key in _cache:
            if datetime.now() < _cache_ttl.get(cache_key, datetime.now()):
                return _cache[cache_key]
        
        # ... (rest of implementation)


# Create a singleton instance (like module.exports = new APIAgent())
agent = APIAgent()
```

### Node.js Equivalent

```javascript
const ClaudeAI = require('./core/claudeAI');
const NewsService = require('./services/newsService');
const { getClaudeTools, executeTool } = require('./tools');

// Simple in-memory cache
const cache = new Map();
const cacheTTL = new Map();

class APIAgent {
    constructor() {
        this.claudeAI = new ClaudeAI();
        this.newsService = new NewsService();
        this.tools = getClaudeTools();
    }

    async analyzeMarketNews(query) {
        // Check cache
        const cacheKey = `analyze_${query.toLowerCase().trim()}`;
        if (cache.has(cacheKey)) {
            if (Date.now() < cacheTTL.get(cacheKey)) {
                return cache.get(cacheKey);
            }
        }

        const systemPrompt = `You are an expert financial analyst AI agent...`;

        try {
            const response = await this.claudeAI.runAgent(
                query,
                this.tools,
                executeTool,
                {
                    system: systemPrompt,
                    maxIterations: 5,
                    temperature: 0.7,
                    maxTokens: 2048
                }
            );

            if (!response || response.trim().length === 0) {
                return 'No analysis could be generated.';
            }

            // Cache for 5 minutes
            cache.set(cacheKey, response);
            cacheTTL.set(cacheKey, Date.now() + 5 * 60 * 1000);

            return response;
        } catch (error) {
            return `Error during analysis: ${error.message.slice(0, 200)}`;
        }
    }

    async findMarketImpactNews(limit = 10) {
        // Similar implementation...
    }
}

// Export singleton
module.exports = new APIAgent();
```

---

## 8. Router/Controller (API Endpoints)

### File: `wise-Trade/app/routers/ai.py`

This is like an **Express Router**. It defines the HTTP endpoints that the frontend calls.

### Python Code with Explanations

```python
from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
import asyncio
from app.LLM.api_agent import agent  # Import the agent singleton

router = APIRouter()  # Like express.Router()


# Request/Response models (like TypeScript interfaces)
class NewsAnalysisRequest(BaseModel):
    query: str
    limit: Optional[int] = 10


class NewsAnalysisResponse(BaseModel):
    analysis: str
    query: str


@router.get("/analyze-news/{query}", response_model=NewsAnalysisResponse)
async def analyze_news_path(query: str, user=Depends(check_ai_access)):
    """
    Analyze news - GET with path parameter
    
    URL: GET /api/ai/analyze-news/tech%20stocks
    
    MERN EQUIVALENT:
    router.get('/analyze-news/:query', checkAIAccess, async (req, res) => {
        const analysis = await agent.analyzeMarketNews(req.params.query);
        res.json({ analysis, query: req.params.query });
    });
    """
    try:
        # Run blocking code in a thread pool (important for FastAPI)
        loop = asyncio.get_event_loop()
        analysis = await loop.run_in_executor(
            None,                           # Use default executor
            agent.analyze_market_news,      # Function to call
            query                           # Argument
        )
        return NewsAnalysisResponse(analysis=analysis, query=query)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error analyzing news: {str(e)}")


@router.get("/analyze-news", response_model=NewsAnalysisResponse)
async def analyze_news_get(query: str, user=Depends(check_ai_access)):
    """
    Analyze news - GET with query parameter
    
    URL: GET /api/ai/analyze-news?query=tech%20stocks
    
    MERN EQUIVALENT:
    router.get('/analyze-news', checkAIAccess, async (req, res) => {
        const analysis = await agent.analyzeMarketNews(req.query.query);
        res.json({ analysis, query: req.query.query });
    });
    """
    try:
        loop = asyncio.get_event_loop()
        analysis = await loop.run_in_executor(None, agent.analyze_market_news, query)
        return NewsAnalysisResponse(analysis=analysis, query=query)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error analyzing news: {str(e)}")


@router.post("/analyze-news", response_model=NewsAnalysisResponse)
async def analyze_news_post(request: NewsAnalysisRequest, user=Depends(check_ai_access)):
    """
    Analyze news - POST with JSON body
    
    URL: POST /api/ai/analyze-news
    Body: { "query": "tech stocks", "limit": 10 }
    
    MERN EQUIVALENT:
    router.post('/analyze-news', checkAIAccess, async (req, res) => {
        const { query } = req.body;
        const analysis = await agent.analyzeMarketNews(query);
        res.json({ analysis, query });
    });
    """
    try:
        loop = asyncio.get_event_loop()
        analysis = await loop.run_in_executor(None, agent.analyze_market_news, request.query)
        return NewsAnalysisResponse(analysis=analysis, query=request.query)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error analyzing news: {str(e)}")


@router.get("/market-impact")
async def get_market_impact_news(limit: int = 10, user=Depends(check_ai_access)):
    """
    Get market impact news
    
    URL: GET /api/ai/market-impact?limit=10
    
    MERN EQUIVALENT:
    router.get('/market-impact', checkAIAccess, async (req, res) => {
        const limit = parseInt(req.query.limit) || 10;
        const result = await agent.findMarketImpactNews(limit);
        res.json(result);
    });
    """
    try:
        loop = asyncio.get_event_loop()
        result = await loop.run_in_executor(None, agent.find_market_impact_news, limit)
        return result
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching market impact news: {str(e)}")
```

### Express.js Equivalent

```javascript
const express = require('express');
const router = express.Router();
const agent = require('../LLM/apiAgent');
const { checkAIAccess } = require('../middleware/auth');

// GET /api/ai/analyze-news/:query
router.get('/analyze-news/:query', checkAIAccess, async (req, res) => {
    try {
        const { query } = req.params;
        const analysis = await agent.analyzeMarketNews(query);
        res.json({ analysis, query });
    } catch (error) {
        res.status(500).json({ detail: `Error analyzing news: ${error.message}` });
    }
});

// GET /api/ai/analyze-news?query=...
router.get('/analyze-news', checkAIAccess, async (req, res) => {
    try {
        const { query } = req.query;
        const analysis = await agent.analyzeMarketNews(query);
        res.json({ analysis, query });
    } catch (error) {
        res.status(500).json({ detail: `Error analyzing news: ${error.message}` });
    }
});

// POST /api/ai/analyze-news
router.post('/analyze-news', checkAIAccess, async (req, res) => {
    try {
        const { query } = req.body;
        const analysis = await agent.analyzeMarketNews(query);
        res.json({ analysis, query });
    } catch (error) {
        res.status(500).json({ detail: `Error analyzing news: ${error.message}` });
    }
});

// GET /api/ai/market-impact?limit=10
router.get('/market-impact', checkAIAccess, async (req, res) => {
    try {
        const limit = parseInt(req.query.limit) || 10;
        const result = await agent.findMarketImpactNews(limit);
        res.json(result);
    } catch (error) {
        res.status(500).json({ detail: `Error fetching market impact news: ${error.message}` });
    }
});

module.exports = router;
```

---

## 9. Complete Flow: From Request to Response

### Step-by-Step Breakdown

```
USER ACTION: Searches "What's happening with Apple stock?"

┌─────────────────────────────────────────────────────────────────────────────┐
│ STEP 1: Frontend sends HTTP request                                         │
├─────────────────────────────────────────────────────────────────────────────┤
│ GET /api/ai/analyze-news?query=What's%20happening%20with%20Apple%20stock?   │
│ Headers: Authorization: Bearer <token>                                       │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ STEP 2: Router receives request (ai.py)                                      │
├─────────────────────────────────────────────────────────────────────────────┤
│ @router.get("/analyze-news")                                                │
│ async def analyze_news_get(query: str):                                     │
│     analysis = await loop.run_in_executor(None, agent.analyze_market_news)  │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ STEP 3: APIAgent.analyze_market_news(query) called (api_agent.py)           │
├─────────────────────────────────────────────────────────────────────────────┤
│ 1. Check cache → Not found                                                  │
│ 2. Create system prompt (financial analyst persona)                         │
│ 3. Call claude_ai.run_agent(query, tools, execute_tool, system_prompt)      │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ STEP 4: Claude AI Agent Loop (claudeAI.py - run_agent)                      │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│ ITERATION 1:                                                                │
│ ┌─────────────────────────────────────────────────────────────────────────┐ │
│ │ Send to Claude API:                                                      │ │
│ │ - User: "What's happening with Apple stock?"                            │ │
│ │ - Tools: [fetch_headlines, search_news, fetch_stock_news]               │ │
│ │ - System: "You are an expert financial analyst..."                      │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│                           │                                                 │
│                           ▼                                                 │
│ ┌─────────────────────────────────────────────────────────────────────────┐ │
│ │ Claude Response:                                                         │ │
│ │ {                                                                        │ │
│ │   "type": "tool_use",                                                    │ │
│ │   "name": "fetch_stock_news",                                            │ │
│ │   "input": { "symbol": "AAPL", "page_size": 10 }                        │ │
│ │ }                                                                        │ │
│ │ (Claude decided to use the stock news tool!)                            │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│                           │                                                 │
│                           ▼                                                 │
│ ┌─────────────────────────────────────────────────────────────────────────┐ │
│ │ execute_tool("fetch_stock_news", {"symbol": "AAPL"})                    │ │
│ │                                                                          │ │
│ │ → news_service.fetch_stock_specific_news("AAPL")                        │ │
│ │ → HTTP call to NewsAPI.org                                              │ │
│ │ → Returns JSON with Apple news articles                                 │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│                           │                                                 │
│                           ▼                                                 │
│ ITERATION 2:                                                                │
│ ┌─────────────────────────────────────────────────────────────────────────┐ │
│ │ Send to Claude API:                                                      │ │
│ │ - Previous messages + Tool result (news articles about Apple)           │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│                           │                                                 │
│                           ▼                                                 │
│ ┌─────────────────────────────────────────────────────────────────────────┐ │
│ │ Claude Response:                                                         │ │
│ │ {                                                                        │ │
│ │   "type": "text",                                                        │ │
│ │   "text": "### 1. Most Impactful News Items\n\n1. **Apple Reports..."   │ │
│ │ }                                                                        │ │
│ │ (Claude analyzed the news and generated the final response!)            │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
│ No more tool calls → Exit loop, return text                                 │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ STEP 5: Response returned to frontend                                        │
├─────────────────────────────────────────────────────────────────────────────┤
│ {                                                                           │
│   "analysis": "### 1. Most Impactful News Items\n\n1. **Apple Reports...", │
│   "query": "What's happening with Apple stock?"                             │
│ }                                                                           │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 10. MERN vs Python Comparison

### Quick Reference Table

| Concept | MERN (Node.js) | Python (FastAPI) |
|---------|----------------|------------------|
| Package Manager | npm | pip |
| Dependencies File | package.json | requirements.txt |
| Environment Variables | dotenv | python-dotenv |
| HTTP Framework | Express | FastAPI |
| Router | express.Router() | APIRouter() |
| Middleware | app.use() | @app.middleware |
| Request Body | req.body | Pydantic model |
| Query Params | req.query | function params |
| Path Params | req.params | function params |
| Async/Await | async/await | async/await |
| Class | class ClassName {} | class ClassName: |
| Constructor | constructor() {} | def __init__(self): |
| Module Export | module.exports | (import directly) |
| JSON Stringify | JSON.stringify() | json.dumps() |
| JSON Parse | JSON.parse() | json.loads() |
| Array Methods | .map(), .filter() | list comprehensions |
| Type Hints | TypeScript | typing module |

### Syntax Comparison

```javascript
// JavaScript/Node.js
class MyService {
    constructor() {
        this.apiKey = process.env.API_KEY;
    }
    
    async doSomething(param) {
        const result = await fetch(url);
        return result.json();
    }
}

const service = new MyService();
module.exports = service;
```

```python
# Python
class MyService:
    def __init__(self):
        self.api_key = os.getenv("API_KEY")
    
    async def do_something(self, param):
        result = await fetch(url)
        return result.json()

service = MyService()
# No export needed - just import the module
```

---

## Summary

The Claude Agent SDK integration in Wise Trade works like this:

1. **Config** (`config.py`) - Loads API keys from environment variables
2. **ClaudeAI** (`claudeAI.py`) - Wraps the Anthropic SDK with an agent loop
3. **Tools** (`api_agent.py`) - Defines what Claude can do (fetch news, search, etc.)
4. **Tool Executor** (`api_agent.py`) - Actually calls the News APIs when Claude requests
5. **APIAgent** (`api_agent.py`) - Business logic layer that orchestrates everything
6. **Router** (`ai.py`) - HTTP endpoints that the frontend calls

The agent loop is the key innovation: Claude can **decide which tools to use**, **call them multiple times**, and **reason about the results** before giving a final answer. This is what makes it an "agent" rather than just a chatbot.

---

## Need Help?

- **Anthropic Documentation**: https://docs.anthropic.com/
- **FastAPI Documentation**: https://fastapi.tiangolo.com/
- **Python Async/Await**: https://docs.python.org/3/library/asyncio.html

