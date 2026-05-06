# Troubleshooting

This document records the main troubleshooting steps taken during the Terraform WordPress deployment. The goal was to diagnose issues systematically across Terraform configuration, AWS networking, EC2 access, cloud-init, user-data execution, Linux services and application health.

## Troubleshooting Approach

I used a layered troubleshooting method rather than changing multiple things at once.

The investigation moved through the following layers:

1. Terraform state and outputs
2. AWS networking and security groups
3. EC2 access using SSH
4. Cloud-init and user-data execution
5. Package installation
6. Linux service health
7. Local HTTP checks
8. Public browser validation

This helped separate infrastructure issues from operating system and application bootstrap issues.

## Initial Symptom

After Terraform created the infrastructure, the public WordPress URL did not load in the browser.

The browser returned:

```text
ERR_CONNECTION_REFUSED
```

This suggested the EC2 instance was reachable, but nothing was accepting traffic on port 80.

## Step 1: Confirm Terraform Outputs

I first checked that Terraform had created the expected outputs:

```bash
terraform output
```

The output confirmed that Terraform had created a public IP address and WordPress URL.

This ruled out a missing output or wrong endpoint as the first cause.

## Step 2: Check AWS Security Group Rules

Next, I checked the Terraform-managed security group.

```bash
terraform state show aws_security_group.wordpress
```

The security group allowed:

```text
HTTP  TCP  80  0.0.0.0/0
SSH   TCP  22  trusted-ip/32
```

This confirmed that inbound HTTP traffic was allowed and SSH was restricted to a trusted IP address.

Because the security group was correct, I avoided making unnecessary network changes and moved deeper into the instance.

## Step 3: Add SSH Debugging Access

The original EC2 instance did not have a key pair attached, which limited debugging access.

Terraform was updated to include:

```hcl
key_name = var.key_name
```

A new EC2 key pair was created and the instance was replaced using:

```bash
terraform apply -replace="aws_instance.wordpress"
```

This allowed SSH access into the instance for proper investigation.

## Step 4: Check Whether Apache Was Running

After connecting to the EC2 instance, I checked the Apache and MariaDB services:

```bash
sudo systemctl status httpd --no-pager
sudo systemctl status mariadb --no-pager
```

The first result showed:

```text
Unit httpd.service could not be found.
Unit mariadb.service could not be found.
```

This meant the issue was not Apache failing to start. Apache and MariaDB had not been installed at all.

That narrowed the problem to the EC2 bootstrap process.

## Step 5: Investigate cloud-init and user-data

Because the application was installed through EC2 user data, I checked cloud-init.

```bash
sudo cloud-init status --long
sudo tail -200 /var/log/cloud-init-output.log
```

Cloud-init had completed very quickly, which was suspicious because a full WordPress installation should take longer.

I then checked whether the instance had received the user-data script:

```bash
sudo cat /var/lib/cloud/instance/user-data.txt | head -80
```

The file was empty or missing during the first failed attempts.

This showed that the EC2 instance had launched, but the local bootstrap script being referenced by Terraform was empty at that stage.

## Step 6: Identify Empty Local Bootstrap Script

I checked the local user-data script from the Terraform project folder:

```bash
cat scripts/wordpress.sh | head -20
```

The file returned no output, meaning `scripts/wordpress.sh` was empty.

This explained why Terraform created the infrastructure but the EC2 instance did not install Apache, PHP, MariaDB or WordPress.

### Fix

The full WordPress bootstrap script was restored into:

```text
scripts/wordpress.sh
```

The EC2 instance was then replaced so user data would run again:

```bash
terraform apply -replace="aws_instance.wordpress"
```

## Step 7: Fix Package Typo

After restoring the script, user data began running, but the package installation failed.

The user-data log showed:

```text
No match for argument: phjson
Error: Unable to find a match: phjson
```

The package name had been mistyped as:

```text
phjson
```

instead of:

```text
php-json
```

Because the script used:

```bash
set -euo pipefail
```

the script stopped immediately when the package installation failed.

### Fix

The package name was corrected.

```bash
php-json
```

The EC2 instance was replaced again so the corrected user-data script could run from first boot.

## Step 8: Resolve Amazon Linux 2023 Curl Conflict

After fixing the package typo, another package issue appeared.

The user-data log showed a conflict between `curl-minimal` and `curl`:

```text
curl-minimal conflicts with curl
```

Amazon Linux 2023 already includes `curl-minimal`, and installing the full `curl` package caused the package installation step to fail.

This again prevented Apache and MariaDB from being installed.

### Fix

I removed `curl` from the `dnf install` package list and left `curl` only in the health check section. Since `curl-minimal` already provides the `curl` command, the health check could still run.

The corrected install list avoided the package conflict.

## Step 9: Validate Service Health

After replacing the EC2 instance with the corrected script, I checked the user-data log again:

```bash
sudo tail -120 /var/log/user-data.log
```

The log showed:

```text
httpd is running
mariadb is running
WordPress install completed successfully
```

I then validated the services directly:

```bash
systemctl is-active httpd
systemctl is-active mariadb
```

Both returned:

```text
active
active
```

This confirmed that Apache and MariaDB were installed and running.

## Step 10: Validate Local HTTP Response

From inside the EC2 instance, I tested the local WordPress endpoint:

```bash
curl -I http://localhost
```

The response returned:

```text
HTTP/1.1 302 Found
Location: http://localhost/wp-admin/install.php
```

This confirmed that Apache, PHP and WordPress were responding locally.

## Step 11: Validate Public Browser Access

Finally, I opened the Terraform output URL in the browser:

```bash
terraform output wordpress_url
```

The WordPress installation page loaded successfully from the public EC2 IP.

This confirmed that the full path was working:

```text
Browser
→ Internet
→ Security Group port 80
→ EC2 public IP
→ Apache
→ PHP
→ WordPress
→ MariaDB
```

## Issues Found and Resolved

| Issue | Symptom | Root Cause | Resolution |
|---|---|---|---|
| No SSH access | Could not inspect EC2 internals | EC2 was launched without a key pair | Added `key_name` to Terraform and replaced the instance |
| Empty user-data script | EC2 launched but Apache was not installed | `scripts/wordpress.sh` was empty | Restored the bootstrap script and rebuilt EC2 |
| Package typo | User data failed during package install | `phjson` was used instead of `php-json` | Corrected package name |
| Curl package conflict | Package installation failed on Amazon Linux 2023 | `curl-minimal` conflicted with installing full `curl` | Removed `curl` from the install list |
| Site not loading | Browser returned connection refused | Apache was not installed or running during failed attempts | Fixed user-data script and rebuilt instance |
| Public IP changed after replacements | Browser used old endpoint during testing | EC2 replacement generated a new public IP | Used `terraform output` after each replacement |

## Commands Used During Troubleshooting

```bash
terraform output
terraform state show aws_security_group.wordpress
terraform state show aws_instance.wordpress
terraform apply -replace="aws_instance.wordpress"

ssh -i ~/Desktop/terraform-wordpress-key-v2.pem ec2-user@<public-ip>

sudo cloud-init status --long
sudo tail -200 /var/log/cloud-init-output.log
sudo cat /var/lib/cloud/instance/user-data.txt | head -80
sudo tail -120 /var/log/user-data.log
sudo systemctl status httpd --no-pager
sudo systemctl status mariadb --no-pager
systemctl is-active httpd
systemctl is-active mariadb
curl -I http://localhost
```

## Lessons Learned

### 1. Check the layer before changing the architecture

The security group was already correct, so repeatedly changing network rules would not have fixed the issue. The problem was inside the EC2 bootstrap process.

### 2. User data must be verified, not assumed

Terraform can create the EC2 instance successfully even if the bootstrap script is empty or incorrect. Checking `/var/lib/cloud/instance/user-data.txt` and `/var/log/user-data.log` was essential.

This reinforced the importance of validating the actual runtime state of the instance rather than assuming that a successful Terraform apply means the application layer was configured successfully.

### 3. Replacing the instance is necessary for first-boot scripts

User data runs at first boot. When changing the bootstrap script, I replaced the EC2 instance to ensure the script ran from a clean state.

```bash
terraform apply -replace="aws_instance.wordpress"
```

### 4. Package names and OS compatibility matter

Small package differences can break automated builds. Amazon Linux 2023 had package behaviour that needed to be handled carefully, especially around `curl-minimal`.

### 5. Outputs prevent stale endpoint testing

Because EC2 replacements can change the public IP, I used Terraform outputs after each rebuild to avoid testing an old endpoint.

## Final Outcome

The final deployment was successful.

Validation evidence:

- Terraform configuration validated successfully
- EC2 instance running in AWS
- Security group allowing HTTP and restricted SSH
- User-data log showing successful WordPress installation
- Apache service active
- MariaDB service active
- Local HTTP check returned a WordPress response
- WordPress installation page loaded publicly in the browser

## Summary

The main issue was not the AWS network configuration. The security group and public subnet were working correctly. The real failures were in the EC2 bootstrap process: an empty user-data file, a mistyped package name, and an Amazon Linux 2023 package conflict.

By troubleshooting layer by layer, I isolated each fault without making unnecessary network or architecture changes. I corrected the bootstrap script, replaced the instance to force a clean first-boot run, and validated the final deployment from both inside the EC2 instance and from the public browser endpoint.