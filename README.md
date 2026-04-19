# AI Course Agent — Solomon OS Skills Extraction Engine

## What It Does
1. Downloads the Google Drive AI course folder
2. Extracts text/knowledge from all materials (PDFs, docs, videos)
3. Builds a searchable knowledge base
4. Lets Russell Tuna query it — "explain how to build an AI agent" → instant answer from the course
5. Creates Solomon Skills from each module

## Architecture
```
Google Drive → Download → Extract (text, audio, video) → Knowledge Graph → Russell Tuna
                                                                      ↓
                                                           Hermes Skills (auto-generated)
```

## Stack
- gdown (Google Drive downloader)
- MarkItDown (already installed — PDF/markdown extraction)
- Whisper (video → text)
- Cognee (knowledge graph — we already have this)
- Russell Tuna (query interface)

## What Gets Built
- `/courses/ai-automation-full/` — downloaded course materials
- `/brain/ai-course-graph/` — cognee knowledge graph
- `/skills/ai-course-*` — auto-generated Hermes skills per module
- Russell Tuna can answer: "What module covers LangChain?" directly from the course

## Use Cases
- "Teach me how to build an AI agent" → Russell reads the course, answers with specifics
- "Find the module about Prompt Engineering" → instant
- Turn the entire course into Hermes skills for other agents to use

## For Be Like You! OS
This IS the Solomon Air classroom. Every learner with the OS gets this course embedded. Premium tier unlocks the AI tutor powered by Russell Tuna.

---

*Built April 19, 2026 — JCPaid Evolution Engine*