# 🚀 Infrastructure as Code: Server Provisioning & Ansible Configuration

A fully automated, zero-touch deployment pipeline that spins up a Linux server and configures it to serve a live web application using Multipass, Cloud-init, and Ansible.

This project demonstrates the transition from manual command-line administration to professional **Infrastructure as Code (IaC)** and **Configuration Management** principles.

---

## 🎯 Objective

The goal of this project is to build a reproducible, scalable infrastructure deployment. Instead of manually SSH-ing into a server to run commands, this project utilizes industry-standard tools to automate:

1. **Zero-Touch Provisioning:** Bootstrapping a VM with pre-authorized SSH keys via `cloud-init`.
2. **Configuration Management:** Using Ansible to orchestrate system updates, install utilities, and harden security (fail2ban).
3. **Application Deployment:** Dynamically pulling a web repository from GitHub and serving it via a templated Nginx configuration.

---

## 🛠️ Architecture & Technologies

* **Hypervisor:** Multipass (Ubuntu VM orchestration)
* **Bootstrapping:** Cloud-init (YAML-based instance initialization)
* **Configuration Management:** Ansible (Agentless automation)
* **Web Server:** Nginx (Configured via Jinja2 templating)
* **Security:** Ed25519 SSH Keys, Fail2ban, strict file ownership.

---

## 🏗️ Project Structure (Ansible Galaxy Standard)

The Ansible configuration adheres to best practices by decoupling logic from variables using standard role structures:

```text
ansible-project/
├── inventory/
│   └── hosts.ini          # Target nodes and connection parameters
├── setup.yml              # The main playbook and global variable definitions
└── roles/
    ├── base/              # System updates, fail2ban, and core utilities
    ├── nginx/             # Nginx installation and Jinja2 (.j2) dynamic templating
    ├── app/               # GitHub repository cloning and permission management
    └── ssh/               # Idempotent SSH key injection

```

---

## 🚀 Execution & Usage

### 1. Provision the Infrastructure

Generate local SSH keys (`ed25519`), define them in `cloud-init.yaml`, and spin up the environment:

```bash
enerate the  ed25519 keys on your local machine
ssh-keygen -t ed25519 -C "project-key-1" -f ~/.ssh/project_key_1
ssh-keygen -t ed25519 -C "project-key-2" -f ~/.ssh/project_key_2
# Launch the VM with cloud-init bootstrapping
multipass launch --name my-server --cloud-init cloud-init.yaml

# Verify IP and configure local ~/.ssh/config for alias access
multipass info my-server

```

### 2. Run the Ansible Playbook

With the infrastructure running and SSH aliases configured, execute the configuration state:

```bash
ansible-playbook -i inventory/hosts.ini setup.yml

```

**Targeted Executions:**
Thanks to Ansible tags, you can re-deploy specific components without running the entire playbook. For example, to just update the web application:

```bash
ansible-playbook -i inventory/hosts.ini setup.yml --tags "app"

```

---

## 🧠 Technical Highlights & Best Practices

1. **DRY (Don't Repeat Yourself) Variables:** Deployment paths (e.g., `project_root_dir`) are defined exactly once globally in `setup.yml`. The `nginx` and `app` roles inherit this variable dynamically, ensuring that changing the deployment directory requires zero changes to the underlying role logic.
2. **Jinja2 Templating:** The Nginx role does not rely on static default configurations. It uses a `.j2` template that dynamically calculates the document root (e.g., pointing directly to the `/dist` build folder of the cloned repository).
3. **Strict Git Security & Idempotency:** Running Git commands as `root` inside directories owned by standard web users (`www-data`) triggers Git's "dubious ownership" security blocks. The `app` role solves this natively by utilizing `become_user: www-data` to execute the clone operation securely, maintaining perfect idempotency on subsequent runs.
4. **Cloud-Init over Manual Copying:** By injecting public keys directly into the hypervisor's launch sequence via `cloud-init`, the project completely bypasses the need for password authentication or manual `ssh-copy-id` commands.

---

## 🌍 Real-World Reflection

This architecture mimics how enterprise fleets are managed.

* **Multipass** acts as a local analog for cloud providers like AWS EC2 or DigitalOcean Droplets.
* **Cloud-init** is the universal standard used across all major cloud providers to bootstrap instances.
* **Ansible** replaces brittle Bash scripts. If a company needs to scale from 1 server to 1,000 servers, this exact `setup.yml` playbook remains unchanged—only the `hosts.ini` inventory needs to be updated.

By abstracting the server state into code, we ensure that if a server dies, a perfect replica can be provisioned and configured in seconds.
