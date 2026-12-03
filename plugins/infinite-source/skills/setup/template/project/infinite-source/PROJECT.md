# {{name}}: project rules

What is particular to this project. The team's general rules (infinite-source/TEAM.md and the files it points to) are installed by the setup; this file is yours and the setup never overwrites it. Settings the tools read are in infinite-source/project.json.

## About
{{user}}

## Checks every feature passes
DRAFT: written by the setup from the general case; {{owner}} rewrites them for this product.
1. **Nothing about one particular case in the code.** Code names no particular customer, record or example it was built on; what is particular lives in data.
2. **It works on a case it was not built on.** A feature that changes what the user sees is shown working on a case nobody looked at while building it, before its epic closes.
3. **No worse than today** (only for parts that make a judgment). Today's version and the new one run on the same stored cases; an agent that did none of the work reads the differences, blind to which side is which.

## Never
- None yet. Add one line per thing agents must never do on this project; `python3 infinite-source/tools/brief.py build` puts them in the agent brief.

## Spend
{{spend}}

## Reports
- **Updates** (an agent landed, a test broke, a check-in found nothing to do): {{updates}}. A few lines each, leading with what changed.
- **Questions and tasks only {{owner}} can do** (rows 2 to 7 of "Who decides" in infinite-source/TEAM.md, a key to add, an account to open): {{human_tasks}}. One item per question or task, with the recommendation and the safe default. The lead reads the answers there at each check-in.
