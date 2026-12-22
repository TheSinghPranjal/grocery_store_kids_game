# Navigation

```
/ splash ─► /welcome (first run) ─► /home
/home ─► /world ─► /store/:id ─► /store/:id/missions ─► /mission/:id ─► result overlay ─► next / shop
                        ├─► /free/:id/:activity
                        └─► /store/:id/manage?tab=stock|warehouse|orders|team|upgrades|decor|departments|customers
/home ─► /missions  /catalogue  /progress?tab=  /daily  /summary  /settings?tab=  /help  /privacy  /about
```
- Back always goes to the logical parent, also when a page was opened directly.
- Leaving a running activity opens the pause menu first.
- A locked store shows its unlock panel; it is never entered.
