<div align="center">
<img src="docs/banner.svg" alt="NEXUS project banner" width="100%" />

![Terraform](https://img.shields.io/badge/Terraform-0e7490?style=for-the-badge) ![AWS](https://img.shields.io/badge/AWS-0e7490?style=for-the-badge) ![Ansible](https://img.shields.io/badge/Ansible-0e7490?style=for-the-badge) ![PowerShell](https://img.shields.io/badge/PowerShell-0e7490?style=for-the-badge)

**NEXUS | Reproducible engineering portfolio**

[Quick start](#quick-start) · [Architecture](#architecture) · [Operations](docs/operations.md) · [License](LICENSE)
</div>

---

## Overview
A reproducible AWS lab and centralized configuration of a local Ubuntu VM and a cloud Ubuntu instance. Includes a disabled-account Active Directory onboarding workflow.

## Architecture
```mermaid
flowchart TD
  Operator --> Terraform --> AWS
  Operator --> Inventory --> Ansible
  Ansible --> AWS
  Ansible --> LocalVM
  Operator --> AD[Optional Active Directory]
```
## Quick start
Prerequisites: Terraform, AWS CLI credentials, existing EC2 SSH key, Ansible and a local Ubuntu VM with SSH key access. Use a dedicated AWS sandbox; resources incur charges.
```bash
cd terraform
terraform init
terraform plan -var='admin_cidr=YOUR_PUBLIC_IP/32' -var='key_name=YOUR_KEY' -out=lab.tfplan
terraform apply lab.tfplan
cd ..
python inventory.py --local YOUR_LOCAL_VM_IP --cloud "$(terraform -chdir=terraform output -raw public_ip)" > inventory.json
ansible-playbook -i inventory.json ansible/site.yml --check --diff
ansible-playbook -i inventory.json ansible/site.yml
```
Replace placeholders before running. Verify SSH host fingerprints independently. The local VM is supplied by you; no site-to-site VPN is created.


## Verification

```bash
python -m unittest discover -s tests -v
```

See [verification record](docs/verification.md) for actual local results. External infrastructure deployment is not certified by these tests.
