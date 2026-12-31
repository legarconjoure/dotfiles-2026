---
name: web-fetcher
description: Fetch web page content as clean markdown/text from a URL. Use when the user provides a URL and wants to read, extract, or analyze its content. Triggers on requests like "fetch this page", "read this URL", "grab the content from", "summarize this article", or any task requiring web page text extraction.
argument-hint: "<URL to fetch>"
allowed-tools: Bash, Read, Write
---

# Web Fetcher

Extract web page content as clean markdown/text from a given URL.

## Input

`$ARGUMENTS` must contain a URL. Accept any valid HTTP/HTTPS URL. If the URL is missing the scheme, prepend `https://`.

If no URL is found in `$ARGUMENTS`, STOP and ask the user for the URL.

## Execution

### Step 1: Fetch the content

Run the fetch script with the target URL:

```bash
python3 ~/.claude/skills/web-fetcher/scripts/fetch.py "<url>"
```

The script tries these sources in order, falling back on failure:

1. **Jina Reader** (`https://r.jina.ai/{url}`) — best markdown quality
2. **defuddle.md** (`https://defuddle.md/{url}`)
3. **markdown.new** (`https://markdown.new/{url}`)
4. **Raw HTML** — direct fetch as last resort

Progress and errors are printed to stderr. Only the final markdown content goes to stdout.

### Step 2: Save to file (optional)

If the user asked to save the content, use the `-o` flag:

```bash
python3 ~/.claude/skills/web-fetcher/scripts/fetch.py "<url>" -o output.md
```

Default filename: slugified version of the page title or domain, e.g. `example-com-article-title.md`.

### Step 3: Return the content

- If the user asked to **read/fetch/extract**: return the markdown content directly in your response.
- If the user asked to **save**: report the saved file path and a 1-2 sentence summary.
- If the user asked to **summarize**: provide a concise summary of the content.

## Rules

1. **Preserve original content** — Do NOT modify, translate, or editorialize the extracted text.
2. **Handle failures gracefully** — If all strategies fail, report the error clearly to the user.
3. **Respect content length** — For very long pages, summarize unless the user explicitly wants the full text.
4. **No binary content** — This skill is for text/HTML pages only. PDFs, images, etc. are not supported.
