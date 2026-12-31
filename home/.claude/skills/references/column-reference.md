# Bug Table Column Reference

## Bug Info Table Columns

| Column | Description | HYPERLINK | Example |
|--------|-------------|-----------|---------|
| Bug | NVBug ID | Yes | `=HYPERLINK("https://nvbugs/5933639","5933639")` |
| Synopsis | Bug title | No | Free text |
| Status | Current state | No | Open, V2C, Awaiting CP, Closed |
| PR main | PR merged to main branch | Yes | `=HYPERLINK("https://github.com/ai-dynamo/dynamo/pull/6689","6689")` |
| PR release | Cherry-pick PR to release branch | Yes | `=HYPERLINK("https://github.com/ai-dynamo/dynamo/pull/6708","6708")` |
| Is Blocker | Priority level | No | P0, P1 |
| Product | Product name | No | Dynamo |
| Remark | Notes on RC, retest info | No | Free text |
| Linear | Linear issue tracker ID | Yes | `=HYPERLINK("https://linear.app/nvidia/issue/DYN-2245","DYN-2245")` |

## Status Transition Rules

| Condition | Status |
|-----------|--------|
| Both PR main + PR release merged | V2C |
| PR main merged, PR release not merged or missing | Awaiting CP |
| No PRs found | Unchanged |
| Already Closed | Skip (no update) |
| Already V2C | Skip (no update) |

## Bug Fix Canvas Columns

| Column | Description |
|--------|-------------|
| Type | fix, feat, chore, docs, ci |
| Reason | Description of the change |
| TPM Approval | Approver + checkmark |
| BugID | NVBug, GitHub Issue, or Linear Issue |
| PIC | Person in charge (Slack user ID) |
| PR Main | GitHub PR number + merge status emoji |
| PR Release | Cherry-pick PR number + merge status emoji |
| Taken In | Which RC (RC1, RC2, etc.) |

## Slack Channel

| Channel | ID |
|---------|-----|
| #swdl-dynamo-release | C08MJ495L76 |

Lookback window: 3 days max.
