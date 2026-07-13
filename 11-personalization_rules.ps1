#################################################################################################################################
##
##  This script:
##    -creates the Personalization Rules template
##
#################################################################################################################################

# TODO: create datasources for old PRs and set values

$templateName = "Personalization Rules"
$sectionName  = "Personalization Rules"
$fieldName = "Personalization Rules - Show Only When"

function Create-Field {
    param([Sitecore.Data.Items.Item]$Section, [string]$FieldName, [string]$FieldType)
    $field = New-Item -Path $Section.Paths.FullPath -Name $FieldName -ItemType "/sitecore/templates/System/Templates/Template Field"
    $field.Editing.BeginEdit() | Out-Null
    $field["Type"] = $FieldType
    $field.Editing.EndEdit() | Out-Null
}

$folder = New-Item -Path "master:/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Common" -Name $templateName -ItemType "/sitecore/templates/System/Templates/Template Folder"
$template = New-Item -Path $folder.Paths.FullPath -Name $templateName -ItemType "/sitecore/templates/System/Templates/Template"
$section = New-Item -Path $template.Paths.FullPath -Name $sectionName -ItemType "/sitecore/templates/System/Templates/Template Section"

Create-Field -Section $section -FieldName $fieldName -FieldType "JSON"

# $standardValues = New-Item -Path $template.Paths.FullPath -Name "__Standard Values" -ItemType $template.Paths.FullPath
# $standardValues.Editing.BeginEdit() | Out-Null
# $standardValues[$hideWhenUserIsAuthenticated] = "0"
# $standardValues[$hideWhenUserIsNotAuthenticated] = "0"
# $standardValues[$hideIfScheduledMaintenanceIsEnabled] = "0"
# $standardValues[$showOnlyWhenZIPCodeIs] = ""
# $standardValues[$showOnlyWhenQueryStringHas] = ""
# $standardValues.Editing.EndEdit() | Out-Null


#################################################################################################################################
##
##  This script:
##    -adds the "Personalization Rules" template to the "Base Template" of component templates
##     (those that use the "Standard Component" template)
##
#################################################################################################################################

$ceStandardComponentId = "{87E03559-ABA5-4DB2-B213-3440B492B501}"
$prTemplate = Get-Item "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Common/Personalization Rules/Personalization Rules"
$prId = $prTemplate.ID.ToString()

$byName = @{}

Get-ChildItem "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Pages/Components" -Recurse | Where-Object { $_.TemplateName -eq "Template" } | ForEach-Object {
    $byName[$_.Name] = $_
}

Get-ChildItem "/sitecore/templates/CE/Pages/Components" -Recurse | Where-Object { $_.TemplateName -eq "Template" } | ForEach-Object {
    $src = $_
    $dst = $byName[$src.Name]
    if (-not $dst) {
        return
    }
    $bases = $src.Fields["__Base template"].Value -split "\|"
    if ($bases -notcontains $ceStandardComponentId) {
        return
    }
    $current = $dst.Fields["__Base template"].Value -split "\|"
    if ($current -contains $prId) {
        return
    }
    $dst.Editing.BeginEdit() | Out-Null
    $dst.Fields["__Base template"].Value = ($current + $prId | Select-Object -Unique) -join "|"
    $dst.Editing.EndEdit() | Out-Null
}


#################################################################################################################################
##
##  This script:
##    -creates a component template to replace Home/login datasources (which use page templates)
##
#################################################################################################################################

$targetPath  = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Pages/Components"
$templateName = "Login"
$srcTemplatePath = "/sitecore/templates/CE/Pages/Custom Pages/Login/Login"
$srcSVPath       = "$srcTemplatePath/__Standard Values"
$baseTemplates = @(
    "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Pages/Base Templates/Standard Component/Standard Component",
    "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Common/Tagging/Analitycs Tagging",
    "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Common/Personalization Rules/Personalization Rules"
)
# CREATE TEMPLATE
$folder   = Get-Item $targetPath
$template = New-Item -Parent $folder -Name $templateName -ItemType "/sitecore/templates/System/Templates/Template"
# SET BASE TEMPLATES
$baseIds = $baseTemplates | ForEach-Object { (Get-Item $_).ID.ToString() }
$template.Editing.BeginEdit() | Out-Null
$template.Fields["__Base template"].Value = $baseIds -join "|"
$template.Editing.EndEdit() | Out-Null
# CLONE SECTIONS + FIELDS
$srcTemplate = Get-Item $srcTemplatePath
foreach ($srcSection in $srcTemplate.Children | Where-Object { $_.TemplateName -eq "Template Section" }) {
    $dstSection = New-Item -Parent $template -Name $srcSection.Name -ItemType "/sitecore/templates/System/Templates/Template Section"
    foreach ($srcField in $srcSection.Children | Where-Object { $_.TemplateName -eq "Template Field" }) {
        $dstField = New-Item -Parent $dstSection -Name $srcField.Name -ItemType "/sitecore/templates/System/Templates/Template Field"
        $dstField.Editing.BeginEdit() | Out-Null
        foreach ($f in $srcField.Fields) {
            if ($f.Name -notlike "__*" -and $f.Value) {
                $dstField.Fields[$f.Name].Value = $f.Value
            }
        }
        if ($srcField.Fields["__Sortorder"].Value) {
            $dstField.Fields["__Sortorder"].Value = $srcField.Fields["__Sortorder"].Value
        }
        $dstField.Editing.EndEdit() | Out-Null
    }
}
# CREATE + COPY STANDARD VALUES
$srcSV = Get-Item $srcSVPath
$dstSV = New-Item -Parent $template -Name "__Standard Values" -ItemType $template.ID
$dstSV.Editing.BeginEdit() | Out-Null
foreach ($f in $srcSV.Fields) {
    if ($f.Name -like "__*" -or -not $f.Value) {
        continue
    }
    if ($dstSV.Fields[$f.Name]) {
        $dstSV.Fields[$f.Name].Value = $f.Value
    }
}
foreach ($n in "__Insert Options","__Masters") {
    if ($srcSV.Fields[$n].Value) {
        $dstSV.Fields[$n].Value = $srcSV.Fields[$n].Value
    }
}
$dstSV.Editing.EndEdit() | Out-Null


#################################################################################################################################
##
##  This script:
##    -creates 8 datasources in "Home/login/" for PR using this new template and current data
##
#################################################################################################################################

# TODO: remove this; add new template to page's base templates

$newTemplate = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Pages/Components/Login"
$loginNames = @(
    "Bill Impact Tool Log In",
    "eBill Alerts Campaign Login",
    "Home Energy Analyzer Tool Login",
    "Inactive Accounts Alerts Campaign Login",
    "Outage Alerts Campaign Login",
    "Personalized Offers Login",
    "Skip The Line Login",
    "Smart Energy Portal Campaign Login"
)

function Copy-FieldsByName {
    param ([Sitecore.Data.Items.Item]$sourceItem, [Sitecore.Data.Items.Item]$targetItem)
    $targetItem.Editing.BeginEdit()
    try {
        foreach ($field in $sourceItem.Fields) {
            if ($field.Name.StartsWith("__")) { continue }
            $targetField = $targetItem.Fields[$field.Name]
            if ($null -ne $targetField) {
                $targetField.Value = $field.Value
            }
        }
    }
    finally {
        $targetItem.Editing.EndEdit()
    }
}

$loginItem = Get-Item "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home/login"
$existingItems = @{}
foreach ($child in $loginItem.Children) {
    $existingItems[$child.Name] = $child
}
$newItems = @()
foreach ($name in $loginNames) {
    if (-not $existingItems.ContainsKey($name)) {
        Write-Warning "Source item not found: $name"
        continue
    }
    $sourceItem = $existingItems[$name]
    $newItem = New-Item -Parent $loginItem -Name $name -ItemType $newTemplate
    Copy-FieldsByName -sourceItem $sourceItem -targetItem $newItem
    Write-Host "Created new login: $($newItem.Paths.FullPath)"
    $newItems += $newItem
}
$normalLogin = New-Item -Parent $loginItem -Name "Normal Login" -ItemType $newTemplate
Copy-FieldsByName -sourceItem $loginItem -targetItem $normalLogin
Write-Host "Created new login: $($normalLogin.Paths.FullPath)"
$newItems += $normalLogin
foreach ($oldItem in $loginItem.Children) {
    if ($newItems.ID -notcontains $oldItem.ID) {
        Write-Host "Deleting old item: $($oldItem.Paths.FullPath)"
        Remove-Item -Path $oldItem.Paths.FullPath -Recurse -Force
    }
}

Write-Host "Login items recreated with new template."

#################################################################################################################################
##
##  This script:
##    -sets values for "Personalization Rules - Show Only When" in datasource according to MVC Personalization Rules
##
#################################################################################################################################

# TODO...



# pages with PRs:

#  1) /residential:
#  "UserAccountsBalance" - Rule "When the user is authenticated"
#       duplicate "Data/Configuration/Users Account Balance/Home - UserAccountsBalance" item
#           show when placeholder is "/scphContent/L2MainContentFull"
#           hide when placeholder is "/scphContent/L2MainContentFull/twoColumn2-1Right_d6c296b2-4ab1-4ef0-b773-fbaba0e47b62"

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "isAuthenticated", "op": "eq", "value": true }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "isAuthenticated", "op": "eq", "value": false }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "zipCode", "op": "startsWith", "value": "49331" }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "zipCode", "op": "notStartsWith", "value": "49331" }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "isInBudgetPlan", "op": "eq", "value": true },
#     { "param": "accounts.serviceType", "op": "eq", "value": "Electric" }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "isInBudgetPlan", "op": "eq", "value": true },
#     { "param": "accounts.serviceType", "op": "eq", "value": "Gas" }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "isInBudgetPlan", "op": "eq", "value": true },
#     { "param": "accounts.serviceType", "op": "eq", "value": "Combo" }
#   ]
# }

# {
#   "mode": "AND",
#   "conditions": [
#     { "param": "isInBudgetPlan", "op": "eq", "value": true },
#     {
#       "mode": "NOT",
#       "conditions": [
#         { "param": "accounts.serviceType", "op": "in", "value": ["Electric", "Gas", "Combo"] }
#       ]
#     }
#   ]
# }

$fieldName = "Personalization Rules - Show Only When"

######

$itemPath = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Configuration/Users Account Balance/Home - UserAccountsBalance"
$json = @'
{
  "mode": "OR",
  "rules": [
    {
      "mode": "AND",
      "conditions": [
        { "param": "pastDueBillsLast12Months", "op": "gte", "value": 2 },
        { "param": "pastDueBillsLast12Months", "op": "lte", "value": 3 }
      ]
    },
    { "param": "pastDueBillsLast12Months", "op": "gte", "value": 4 },
    {
      "mode": "AND",
      "conditions": [
        { "param": "lowIncome", "op": "eq", "value": true },
        { "param": "incomeType", "op": "eq", "value": "AC_Gas" }
      ]
    },
    {
      "mode": "AND",
      "conditions": [
        { "param": "lowIncome", "op": "eq", "value": true },
        { "param": "incomeType", "op": "eq", "value": "Electric" }
      ]
    },
    {
      "mode": "AND",
      "conditions": [
        { "param": "lowIncome", "op": "eq", "value": true },
        { "param": "incomeType", "op": "eq", "value": "Gas" }
      ]
    }
  ]
}
'@

function Set-PR {
    param ($currentItemPath, $currentJson)
    $item = Get-Item $currentItemPath
    $item.Editing.BeginEdit()
    try {
        $item.Fields[$fieldName].Value = $currentJson
    }
    finally {
        $item.Editing.EndEdit()
    }
}
Set-PR $itemPath $json


#   "Billboard"
#   

#  2) /residential/account-and-billing/billing-and-payment
#  3) /residential/account-and-billing/billing-and-payment/budget-plan /sitecore/content/Configuration/Alert Banners/DataSources/WebsiteWideAlertBanners
#  4) /residential/account-and-billing/my-energy-analyzer
#  5) /residential/account-and-billing/my-energy-analyzer-setup
#  6) /residential/account-and-billing/start-stop-service
#  7) /business
#  8) /customer/account/dashboard
#  9) /login
# 10) /search
