#################################################################################################################################
##
##  This script:
##    -creates "HEADLESS_TENANT/Validation Rules/Field Rules/" folders in "/sitecore/system/Settings/Project"
##    -copies custom "Field Rules" (Validation Rules)
##
#################################################################################################################################

$db = "master:"
$projectRoot = "/sitecore/system/Settings/Project"
$tenantName = "HEADLESS_TENANT"
$sourceFieldRules = "/sitecore/system/Settings/Validation Rules/Field Rules/CE"
$targetFieldRules = "$projectRoot/$tenantName/Validation Rules/Field Rules"
$templateRoot = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"
$folderTemplate = "/sitecore/templates/Common/Folder"
# 1) Create /Project/HEADLESS_TENANT
$tenantPath = "$db$projectRoot/$tenantName"
if (-not (Test-Path $tenantPath)) {
    New-Item -Path "$db$projectRoot" -Name $tenantName -ItemType $folderTemplate| Out-Null
}
# 2) Create Validation Rules folder
$validationRulesPath = "$tenantPath/Validation Rules"
if (-not (Test-Path $validationRulesPath)) {
    New-Item -Path $tenantPath -Name "Validation Rules" -ItemType $folderTemplate| Out-Null
}
# 3) Create Field Rules folder
$fieldRulesPath = "$validationRulesPath/Field Rules"
if (-not (Test-Path $fieldRulesPath)) {
    New-Item -Path $validationRulesPath -Name "Field Rules" -ItemType $folderTemplate| Out-Null
}
# 4) Copy CE Field Rules
Get-ChildItem -Path "$db$sourceFieldRules" | ForEach-Object {
    $targetItemPath = "$db$targetFieldRules/$($_.Name)"
    if (-not (Test-Path $targetItemPath)) {
        Copy-Item -Path $_.Paths.FullPath -Destination "$db$targetFieldRules" -Recurse -Force
    }
}


#################################################################################################################################
##
##  This script:
##    -fixs references to Validation Rules in templates folder
##
#################################################################################################################################

$sourceRoot = "master:/sitecore/system/Settings/Validation Rules/Field Rules/CE"
$targetRoot = "master:/sitecore/system/Settings/Project/HEADLESS_TENANT/Validation Rules/Field Rules"
$templateRoot = "master:/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"
$idMap = @{}
Get-ChildItem -Path $sourceRoot | ForEach-Object {
    $sourceItem = $_
    $targetItem = Get-Item "$targetRoot/$($sourceItem.Name)" -ErrorAction SilentlyContinue
    if ($targetItem) {
        $idMap[$sourceItem.ID.ToString()] = $targetItem.ID.ToString()
    }
}
Get-ChildItem -Path $templateRoot -Recurse | ForEach-Object {
    $item = $_
    $needsSave = $false
    $item.Editing.BeginEdit() | Out-Null
    try {
        foreach ($field in $item.Fields) {
            if (-not $field -or [string]::IsNullOrEmpty($field.Value)) {
                continue
            }
            foreach ($oldId in $idMap.Keys) {
                if ($field.Value -like "*$oldId*") {
                    $field.Value = $field.Value -replace [regex]::Escape($oldId), $idMap[$oldId]
                    $needsSave = $true
                }
            }
        }
    }
    finally {
        if ($needsSave) {
            $item.Editing.EndEdit() | Out-Null
            Write-Host "Updated: $($item.Paths.FullPath)"
        } else {
            $item.Editing.CancelEdit() | Out-Null
        }
    }
}

Write-Host "Done."

#################################################################################################################################
##
##  This script:
##    -creates a "Custom Validation Rules" section in "SlideCarouselItem" template
##    -creates two Integer fields: "Min Slides" and "Max Slides"
##    -adds values 3 and 5 in Standard Values 
##
#################################################################################################################################

$db = "master:"
$templatePath = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Pages/Components/SlideCarouselItem"
$sectionName = "Custom Validation Rules"
$minFieldName = "Min Slides"
$maxFieldName = "Max Slides"
$template = Get-Item "$db$templatePath"
# Create section
$section = New-Item -Path $template.Paths.FullPath -Name $sectionName -ItemType "/sitecore/templates/System/Templates/Template Section"
# Helper to create Integer field
function Ensure-IntegerField($section, $fieldName) {
    $field = New-Item -Path $section.Paths.FullPath -Name $fieldName -ItemType "/sitecore/templates/System/Templates/Template Field"
    $field.Editing.BeginEdit() | Out-Null
    try {
        $field.Fields["Type"].Value = "Integer"
    }
    finally {
        $field.Editing.EndEdit() | Out-Null
    }
}
Ensure-IntegerField $section $minFieldName
Ensure-IntegerField $section $maxFieldName
# Set Standard Values
$sv = Get-Item "$($template.Paths.FullPath)/__Standard Values"
$sv.Editing.BeginEdit() | Out-Null
try {
    $sv.Fields[$minFieldName].Value = "3"
    $sv.Fields[$maxFieldName].Value = "5"
}
finally {
    $sv.Editing.EndEdit() | Out-Null
}

Write-Host "Done."
