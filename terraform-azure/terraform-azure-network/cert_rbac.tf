# RBAC-authorised Key Vault (all environments) replacing the access policy vault in cert.tf.
# Certificates and secrets are moved across in a follow-up change.
resource "azurerm_key_vault" "kv_rbac" {
  name                        = "${var.resource_name_prefix}-rbkv"
  resource_group_name         = var.resource_group
  location                    = var.location
  tenant_id                   = data.azurerm_client_config.az_config.tenant_id
  enabled_for_disk_encryption = true
  soft_delete_retention_days  = 7
  purge_protection_enabled    = true
  sku_name                    = "standard"
  enable_rbac_authorization   = true
  # Public endpoint stays firewalled (default Deny); trusted Azure services bypass it and
  # the deploy workflow temporarily allows the runner IP.
  public_network_access_enabled = true

  network_acls {
    bypass                     = "AzureServices"
    default_action             = "Deny"
    ip_rules                   = var.github_runner_ip != "" ? ["${var.github_runner_ip}/32"] : []
    virtual_network_subnet_ids = var.environment != "development" ? [azurerm_subnet.agw_snet[0].id] : []
  }

  lifecycle {
    # ip_rules are managed temporarily by the deploy workflow
    ignore_changes = [tags, network_acls[0].ip_rules]
  }

  #checkov:skip=CKV_AZURE_189:Firewalled (default Deny); public endpoint needed for trusted services and the deploy runner
  #checkov:skip=CKV2_AZURE_32:Private endpoint requires a self-hosted runner
}

# All environments: Terraform / GitHub Actions manage certificates and issuers, read secrets
resource "azurerm_role_assignment" "kv_rbac_gh_certificates" {
  scope                            = azurerm_key_vault.kv_rbac.id
  role_definition_name             = "Key Vault Certificates Officer"
  principal_id                     = data.azurerm_client_config.az_config.object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "kv_rbac_gh_secrets" {
  scope                            = azurerm_key_vault.kv_rbac.id
  role_definition_name             = "Key Vault Secrets Officer"
  principal_id                     = data.azurerm_client_config.az_config.object_id
  skip_service_principal_aad_check = true
}

# Test and Production only: App Service resource provider: import the custom domain certificate
resource "azurerm_role_assignment" "kv_rbac_as_secrets" {
  count = var.environment != "development" ? 1 : 0

  scope                            = azurerm_key_vault.kv_rbac.id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = var.as_service_principal_object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "kv_rbac_as_certificates" {
  count = var.environment != "development" ? 1 : 0

  scope                            = azurerm_key_vault.kv_rbac.id
  role_definition_name             = "Key Vault Certificate User"
  principal_id                     = var.as_service_principal_object_id
  skip_service_principal_aad_check = true
}

# Test and Production only: Application Gateway managed identity: read the TLS certificate
resource "azurerm_role_assignment" "kv_rbac_mi_secrets" {
  count = var.environment != "development" ? 1 : 0

  scope                            = azurerm_key_vault.kv_rbac.id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = azurerm_user_assigned_identity.kv_mi[0].principal_id
  skip_service_principal_aad_check = true
}

# Data-plane RBAC can take a few minutes to propagate after the role assignment is created
resource "terraform_data" "kv_rbac_propagation" {
  count = var.environment != "development" ? 1 : 0

  triggers_replace = [azurerm_role_assignment.kv_rbac_gh_certificates.id]

  provisioner "local-exec" {
    command = "sleep 120"
  }
}

# Test and Production only
resource "azurerm_key_vault_certificate_issuer" "kv_rbac_ca" {
  count = var.environment != "development" ? 1 : 0

  name          = var.kv_certificate_authority_label
  key_vault_id  = azurerm_key_vault.kv_rbac.id
  provider_name = var.kv_certificate_authority_name
  account_id    = var.kv_certificate_authority_username
  password      = var.kv_certificate_authority_password

  admin {
    email_address = var.kv_certificate_authority_admin_email
    first_name    = var.kv_certificate_authority_admin_first_name
    last_name     = var.kv_certificate_authority_admin_last_name
    phone         = var.kv_certificate_authority_admin_phone_no
  }

  lifecycle {
    ignore_changes = [admin]
  }

  depends_on = [terraform_data.kv_rbac_propagation]
}
