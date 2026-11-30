# Energy test policy

`energy_proxy.c` counts deterministic native work (activated cells, scheduler waves and work units). It queries host energy information only when such a counter is actually exposed. Absence of a hardware counter produces `joules=UNAVAILABLE`; the release never derives an invented Joule value from timing or utilization.
