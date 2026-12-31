---
name: dynamo-bug-table
description: Update Dynamo release bug tracking table by cross-referencing a Bug Fix Canvas with a Bug Info Table, checking PR merge status via GitHub, and fetching recent Slack context. Use when asked to: (1) Update the dynamo bug table, (2) Cross-reference bug fixes with the bug tracker, (3) Generate an updated bug TSV with HYPERLINK formulas, (4) Check which bugs have been fixed in which RC.
---

# Dynamo Bug Table Updater

Update the Dynamo release bug tracking table by cross-referencing two inputs, checking GitHub PR status, and fetching Slack context.

## Inputs

User provides TWO blocks of text:

1. **Bug Fix Canvas** — Table of approved fixes with columns: Type, Reason, TPM Approval, BugID, PIC, PR Main, PR Release, Taken In
2. **Bug Info Table** — The tracker table with columns: Bug, Synopsis, Status, PR main, PR release, Is Blocker, Product, Remark, Linear

## Workflow

### Step 1: Parse Inputs

Parse both tables from the user's message. Extract:
- From Canvas: PR numbers (main + release), Linear issue IDs, NVBug IDs, RC taken-in info
- From Bug Table: All existing rows with current field values

### Step 2: Fetch Slack Context (3-day lookback)

Fetch recent messages from `#swdl-dynamo-release` (C08MJ495L76) for additional context on bug fixes, PR merges, and Linear issue mappings.

```bash
python3 scripts/slack_fetch.py --channels swdl-dynamo-release --days 3 --output-dir /tmp/dynamo-bug-table
```

Use the dynamo-slack-summary skill's `slack_fetch.py` script. Read the output JSON for context.

### Step 3: Check PR Merge Status via GitHub

For every PR number found in the Canvas or Bug Table, check merge status:

```bash
gh pr view <PR_NUMBER> --repo ai-dynamo/dynamo --json state,mergedAt,number
```

Batch check using the helper script:

```bash
python3 scripts/check_prs.py <PR1> <PR2> <PR3> ...
```

This outputs JSON with each PR's merge status.

### Step 4: Update Bug Table

For each row in the Bug Info Table, apply these rules **in order**:

1. **Skip Closed rows** — If Status is "Closed", leave ALL fields intact. Do not modify.
2. **Skip V2C rows** — If Status is already "V2C", leave ALL fields intact. Do not modify.
3. **Match bugs to canvas fixes** — Cross-reference by NVBug ID, Linear issue ID, or PR number.
4. **Fill PR links** — If a bug's PR main or PR release is empty but found in the Canvas, fill it in.
5. **Fill Linear issue** — If empty but found in Canvas or Slack, fill it in. If not found anywhere, leave blank.
6. **Update Status**:
   - Both PR main AND PR release **merged** → Status = `V2C`
   - PR main merged but PR release **not merged or not created** → Status = `Awaiting CP`
   - No PRs found → Status unchanged (leave as-is)
7. **Update Remark** — Add which RC the fix landed in (from Canvas "Taken In" column). Preserve existing remark text.

### Step 5: Format Output as TSV

Generate TSV with these exact columns:
```
Bug	Synopsis	Status	PR main	PR release	Is Blocker	Product	Remark	Linear
```

**HYPERLINK formatting rules:**
- Bug IDs: `=HYPERLINK("https://nvbugs/XXXXXXX","XXXXXXX")`
- PR links: `=HYPERLINK("https://github.com/ai-dynamo/dynamo/pull/NNNN","NNNN")`
- Linear issues: `=HYPERLINK("https://linear.app/nvidia/issue/DYN-XXXX","DYN-XXXX")`
- Empty fields: leave blank (no formula)

### Step 6: Flag New Bugs

If Slack messages mention bugs (NVBug IDs or Linear issues) NOT present in the Bug Info Table, append a section after the TSV:

```
## Newly Found Bugs (not in table)
- <BugID>: <brief description from Slack>
```

If none found, omit this section.

### Step 7: Deliver

1. Save TSV to `~/workspace/bug-table-updated.tsv`
2. Send the full TSV in a code block to the user via Slack
3. If new bugs were flagged, mention them after the TSV

## Rules

1. **Never guess Linear issue IDs** — If not found in Canvas, Slack, or Bug Table, leave blank.
2. **Never modify Closed or V2C rows** — Skip entirely.
3. **Always use `gh` CLI for PR status** — Do not rely solely on emoji indicators in the Canvas.
4. **Every row must appear in output** — No rows may be dropped.
5. **Preserve existing data** — Only add/update fields, never remove existing values.
6. **NVBug URL format** — Always `https://nvbugs/XXXXXXX`.
