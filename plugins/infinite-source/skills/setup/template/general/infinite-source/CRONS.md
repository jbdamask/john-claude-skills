# Lead crons

This table is the schedule for the lead's jobs, because session jobs die with the session and expire 30 days after creation (7 days for jobs made on Claude Code before 2.1.330). A new lead creates any missing job with its prompt word for word. The setup rewrites this file, so live job ids and expiry dates never go in it: `python3 infinite-source/tools/crons.py record <id> <job id>` keeps them in ~/.infinite-source/{{slug}}/crons.json. Times are local. Prompts stay one line and point at repo files.

| id | cron | prompt |
|---|---|---|
| check-in | `17 * * * *` | `INFINITE SOURCE CHECK-IN (lead): follow infinite-source/LEAD.md "Check-in" exactly.` |
| strategist | `47 16 * * 2` | `INFINITE SOURCE STRATEGIST (lead): run the idea round in infinite-source/STRATEGIST.md, then file a bead "Strategist <UTC date>" -l role:strategist -d "Follow your brief." and spawn one unnamed one-shot agent on it with subagent_type "strategist"; post its "Report to {{owner}}" unchanged.` |
| gardener | `17 17 * * 2` | `INFINITE SOURCE GARDENER (lead): file a bead "Gardener <UTC date>" -l role:gardener -d "Follow your brief." and spawn one unnamed one-shot agent on it with subagent_type "gardener"; post its "Report to {{owner}}" unchanged.` |
