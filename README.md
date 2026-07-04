# DevOps Engineering — Hands-On Projects & Reflections

Practical DevOps engineering built on the [roadmap.sh](https://roadmap.sh/projects) project track.

Each project here is a working implementation with a reflection section explaining the real-world reasoning behind every design decision — not just "how to do it" but "why engineers actually do it this way in production."

---

## Projects

| Project | Skills Demonstrated | Status |
|---|---|---|
| [**Server Performance Stats**](./Server%20Performance%20Stats) | Bash scripting · Linux internals · `/proc` filesystem · kernel metrics | ✅ Done |
| [**Configuration Management**](./Configuration%20Management) | Ansible · idempotent playbooks · inventory · server provisioning | ✅ Done |
| [**Log Archive Tool**](./Log%20Archive%20Tool) | Bash · cron scheduling · log rotation · compression | ✅ Done |
| *(More projects in progress...)* | | |

---

## What makes this different

Most tutorials show you the commands. This repo shows you the reasoning:

- Why Ansible playbooks must be idempotent — and what breaks in production when they aren't
- Why log rotation matters and how to do it safely without data loss
- How Linux exposes system metrics through the kernel and what each one actually tells you
- How real engineering teams think about these tools, not just how to install them

---

## Author

**Youssef Elnaggar** · DevOps & Cloud Engineer  
[github.com/joue-zero](https://github.com/joue-zero)
