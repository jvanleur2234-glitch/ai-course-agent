#!/bin/bash
# AI Course Extraction Engine
# Downloads Google Drive AI course, extracts knowledge, builds skills

set -e

COURSE_FOLDER_ID="19V_w3MdX8vQ8pdD9-UkDpNdAW0RSB-mp"
OUTPUT_DIR="/home/workspace/ai-course-agent/courses/ai-automation-full"
SKILLS_DIR="/home/workspace/ai-course-agent/skills"
GRAPH_DIR="/home/workspace/ai-course-agent/brain"

echo "=== AI Course Agent — Starting Extraction ==="

# Step 1: Download Google Drive folder
echo "[1/5] Downloading course materials..."
mkdir -p "$OUTPUT_DIR"
cd "$OUTPUT_DIR"
gdown --folder "$COURSE_FOLDER_ID" --quiet 2>/dev/null || echo "Note: gdown may need cookies auth for shared drives"

# Step 2: Install dependencies
echo "[2/5] Installing dependencies..."
pip install -q gdown pymupdf whisper cognee 2>/dev/null

# Step 3: Extract text from all PDFs and documents
echo "[3/5] Extracting text from documents..."
find "$OUTPUT_DIR" -type f \( -name "*.pdf" -o -name "*.docx" -o -name "*.txt" -o -name "*.md" \) | while read f; do
  echo "  Extracting: $(basename "$f")"
  filename=$(basename "$f" | sed 's/\.[^.]*$//')
  if [[ "$f" == *.pdf ]]; then
    python3 -c "import fitz; doc=fitz.open('$f'); print('\n'.join([p.get_text() for p in doc]))" > "$OUTPUT_DIR/${filename}.txt" 2>/dev/null || true
  elif [[ "$f" == *.docx ]]; then
    markitdown "$f" > "$OUTPUT_DIR/${filename}.md" 2>/dev/null || true
  fi
done

# Step 4: Transcribe any videos
echo "[4/5] Checking for videos to transcribe..."
find "$OUTPUT_DIR" -type f \( -name "*.mp4" -o -name "*.mov" -o -name "*.avi" \) | while read f; do
  echo "  Transcribing: $(basename "$f")"
  filename=$(basename "$f" | sed 's/\.[^.]*$//')
  whisper "$f" --model tiny --fp16 False --output_dir "$OUTPUT_DIR" --quiet 2>/dev/null || true
done

# Step 5: Build knowledge graph with cognee
echo "[5/5] Building knowledge graph..."
python3 << 'EOF'
import cognee
import os
import glob

text_files = glob.glob("/home/workspace/ai-course-agent/courses/ai-automation-full/**/*.txt", recursive=True)
text_files += glob.glob("/home/workspace/ai-course-agent/courses/ai-automation-full/**/*.md", recursive=True)

cognee.clear()
for f in text_files:
    try:
        with open(f, 'r', errors='ignore') as file:
            content = file.read()[:10000]  # First 10K chars per file
            if content.strip():
                cognee.add([content], "ai_course")
                print(f"  Added: {os.path.basename(f)}")
    except Exception as e:
        print(f"  Skipped {f}: {e}")

cognee.cognify()
print("Knowledge graph built successfully!")
EOF

echo "=== Extraction Complete ==="
echo "Course materials: $OUTPUT_DIR"
echo "Next: Russell Tuna can query the knowledge graph"
echo "Run: python3 /home/workspace/ai-course-agent/query_course.py \"your question\""