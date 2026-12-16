# RBAC-authorised Key Vault replacing the access policy vault in cert.tf.
# Certificates and secrets are moved across in a follow-up change.
resource "azurerm_key_vault" "kv_rbac" {
  # Key Vault only deployed to the Test and Production subscription
  count = var.environment != "development" ? 1 : 0

  name                        = "${var.resource_name_prefix}-kv-rbac"
  resource_group_name         = var.resource_group
  location                    = var.location
  tenant_id                   = data.azurerm_client_config.az_config.tenant_id
  enabled_for_disk_encryption = true
  soft_delete_retention_days  = 7
  purge_protection_enabled    = true
  sku_name                    = "standard"
  enable_rbac_authorization   = true

  network_acls {
    bypass                     = "AzureServices"
    default_action             = "Deny"
    ip_rules                   = var.github_runner_ip != "" ? ["${var.github_runner_ip}/32"] : []
    virtual_network_subnet_ids = [azurerm_subnet.agw_snet[0].id]
  }

  lifecycle {
    ignore_changes = [tags]
  }

  #checkov:skip=CKV_AZURE_189:Firewall restricts public access
  #checkov:skip=CKV2_AZURE_32:Private endpoint requires a self-hosted runner
}

# Terraform / GitHub Actions: manage certificates and issuers, read secrets
resource "azurerm_role_assignment" "kv_rbac_gh_certificates" {
  count = var.environment != "development" ? 1 : 0

  scope                = azurerm_key_vault.kv_rbac[0].id
  role_definition_name = "Key Vault Certificates Officer"
  principal_id         = data.azurerm_client_config.az_config.object_id
}

resource "azurerm_role_assignment" "kv_rbac_gh_secrets" {
  count = var.environment != "development" ? 1 : 0

  scope                = azurerm_key_vault.kv_rbac[0].id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.az_config.object_id
}

# App Service resource provider: import the custom domain certificate
resource "azurerm_role_assignment" "kv_rbac_as_secrets" {
  count = var.environment != "development" ? 1 : 0

  scope                = azurerm_key_vault.kv_rbac[0].id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.as_service_principal_object_id
}

resource "azurerm_role_assignment" "kv_rbac_as_certificates" {
  count = var.environment != "development" ? 1 : 0

  scope                = azurerm_key_vault.kv_rbac[0].id
  role_definition_name = "Key Vault Certificate User"
  principal_id         = var.as_service_principal_object_id
}

# Application Gateway managed identity: read the TLS certificate
resource "azurerm_role_assignment" "kv_rbac_mi_secrets" {
  count = var.environment != "development" ? 1 : 0

  scope                = azurerm_key_vault.kv_rbac[0].id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.kv_mi[0].principal_id
}

resource "azurerm_key_vault_certificate_issuer" "kv_rbac_ca" {
  count = var.environment != "development" ? 1 : 0

  name          = var.kv_certificate_authority_label
  key_vault_id  = azurerm_key_vault.kv_rbac[0].id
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

  depends_on = [azurerm_role_assignment.kv_rbac_gh_certificates]
}
