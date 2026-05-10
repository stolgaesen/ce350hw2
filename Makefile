# =============================================================================
# CE 350 - Assignment 02 - Part B
# Codebase Review and Engineering Action Plan Pipeline
# Author : Samet Tolga Esen
# ID     : 20210601024
# =============================================================================
# Pipeline (DAG):
#
#   codebase.txt
#       |--> quality.md  --> quality.sum.md  ----+
#       |--> perf.md     --> perf.sum.md     ----+--> concatenated.md
#       \--> security.md --> security.sum.md ----+         |
#                                                          v
#                                                    refined.md
#                                                          |
#                                                          v
#                                                    action.plan.md
#
# Run with parallel execution:
#   make -j
#
# Reset everything:
#   make clean
# =============================================================================

ASK := ./ask
SRC := codebase.txt

# Default target: build the final action plan.
.PHONY: all clean
all: action.plan.md

# -----------------------------------------------------------------------------
# Phase 1 -- FAN-OUT (three parallel analyses, each calls ask once)
# -----------------------------------------------------------------------------

quality.md: $(SRC)
	@echo ">>> [1/8] quality analysis"
	@printf 'Analyze the codebase below for CODE QUALITY.\n\
Focus on readability, structure, and duplication.\n\
Output 5 to 7 markdown bullets.\n\
Each bullet MUST follow the format: "problem -> fix".\n\
No preamble, no closing remarks, no code blocks.\n\
\n--- CODEBASE ---\n' \
	  | cat - $(SRC) \
	  | $(ASK) -s "You are a senior code reviewer. Output plain markdown bullets only." \
	  > $@

perf.md: $(SRC)
	@echo ">>> [2/8] performance analysis"
	@printf 'Analyze the codebase below for PERFORMANCE.\n\
Focus on bottlenecks and inefficiencies.\n\
Output 5 to 7 markdown bullets.\n\
Each bullet MUST follow the format: "issue -> optimization".\n\
No preamble, no closing remarks, no code blocks.\n\
\n--- CODEBASE ---\n' \
	  | cat - $(SRC) \
	  | $(ASK) -s "You are a senior performance engineer. Output plain markdown bullets only." \
	  > $@

security.md: $(SRC)
	@echo ">>> [3/8] security analysis"
	@printf 'Analyze the codebase below for SECURITY.\n\
Focus on vulnerabilities and unsafe patterns.\n\
Output 5 to 7 markdown bullets.\n\
Each bullet MUST follow the format: "risk -> mitigation".\n\
No preamble, no closing remarks, no code blocks.\n\
\n--- CODEBASE ---\n' \
	  | cat - $(SRC) \
	  | $(ASK) -s "You are a senior security engineer. Output plain markdown bullets only." \
	  > $@

# -----------------------------------------------------------------------------
# Phase 2 -- LOCAL SUMMARIZATION (compress each branch to exactly 5 bullets)
# -----------------------------------------------------------------------------

quality.sum.md: quality.md
	@echo ">>> [4/8] summarize quality"
	@printf 'Compress the report below into EXACTLY 5 markdown bullets.\n\
Keep ONLY actionable items.\n\
Each bullet MUST keep the "problem -> fix" form.\n\
No preamble, no closing remarks.\n\
\n--- REPORT ---\n' \
	  | cat - $< \
	  | $(ASK) -s "You compress technical reports without losing meaning." \
	  > $@

perf.sum.md: perf.md
	@echo ">>> [5/8] summarize performance"
	@printf 'Compress the report below into EXACTLY 5 markdown bullets.\n\
Keep ONLY actionable items.\n\
Each bullet MUST keep the "issue -> optimization" form.\n\
No preamble, no closing remarks.\n\
\n--- REPORT ---\n' \
	  | cat - $< \
	  | $(ASK) -s "You compress technical reports without losing meaning." \
	  > $@

security.sum.md: security.md
	@echo ">>> [6/8] summarize security"
	@printf 'Compress the report below into EXACTLY 5 markdown bullets.\n\
Keep ONLY actionable items.\n\
Each bullet MUST keep the "risk -> mitigation" form.\n\
No preamble, no closing remarks.\n\
\n--- REPORT ---\n' \
	  | cat - $< \
	  | $(ASK) -s "You compress technical reports without losing meaning." \
	  > $@

# -----------------------------------------------------------------------------
# Phase 3 -- CONCAT REPORT (shell only, NO LLM call here)
# -----------------------------------------------------------------------------

concatenated.md: quality.sum.md perf.sum.md security.sum.md
	@echo ">>> [7/8] concatenating summaries (shell only)"
	@{ \
	  echo "## Code Quality"; \
	  cat quality.sum.md; \
	  echo ""; \
	  echo "## Performance"; \
	  cat perf.sum.md; \
	  echo ""; \
	  echo "## Security"; \
	  cat security.sum.md; \
	} > $@

# -----------------------------------------------------------------------------
# Phase 4 -- FAN-IN #1 (LLM Refine: dedupe, keep high-signal issues)
# -----------------------------------------------------------------------------

refined.md: concatenated.md
	@echo ">>> [8/8] refining (dedupe + high-signal)"
	@printf 'Refine the report below.\n\
Keep the three sections exactly: ## Code Quality, ## Performance, ## Security.\n\
Remove duplicate or overlapping items across sections.\n\
Keep ONLY high-signal, actionable issues.\n\
Preserve the markdown headings.\n\
No preamble, no closing remarks.\n\
\n--- REPORT ---\n' \
	  | cat - $< \
	  | $(ASK) -s "You are a senior engineering reviewer." \
	  > $@

# -----------------------------------------------------------------------------
# Phase 5 -- FAN-IN #2 (Final prioritized engineering action plan)
# -----------------------------------------------------------------------------

action.plan.md: refined.md
	@echo ">>> [done] producing final engineering action plan"
	@printf 'Convert the refined report below into a final ENGINEERING ACTION PLAN.\n\
Output a markdown document that starts with the heading: # Engineering Action Plan\n\
For every action item include:\n\
  - Priority: High | Medium | Low\n\
  - Effort:   Small | Medium | Large\n\
Group items under: ## Code Quality, ## Performance, ## Security.\n\
At the end, add a section "## Execution Order" that lists items\n\
in the order they should be executed (highest priority and\n\
smallest effort first).\n\
No preamble, no closing remarks.\n\
\n--- REFINED REPORT ---\n' \
	  | cat - $< \
	  | $(ASK) -s "You are a senior engineering manager producing a delivery plan." \
	  > $@

# -----------------------------------------------------------------------------
# Cleanup
# -----------------------------------------------------------------------------

clean:
	rm -f quality.md perf.md security.md \
	      quality.sum.md perf.sum.md security.sum.md \
	      concatenated.md refined.md action.plan.md
