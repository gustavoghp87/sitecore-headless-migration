#################################################################################################################################
##
##  This script:
##    -copies the pages tree but using the new templates (witch inherits from the SXA + Headless Page templates)
##    -copies the archived pages folder in "Data" but using the new templates (SXA + Headless)
##
#################################################################################################################################

# TODO: fix content items in Pages

$sourceRoot = "master:/sitecore/content/Home"
$targetRoot = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home"
$sourceTemplateRoot = "/sitecore/templates/CE"
$targetTemplateRoot = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"
$fieldsToInclude = @("__Workflow", "__Workflow state", "__Field validation", "__Field read-only")

function Copy-FieldsByName {
    param ([Sitecore.Data.Items.Item]$sourceItem, [Sitecore.Data.Items.Item]$targetItem)
    foreach ($sourceField in $sourceItem.Fields) {
        if ($sourceField.Name.StartsWith("__") -and -not ($fieldsToInclude -contains $sourceField.Name)) {
            continue
        }
        if ($sourceField.Shared -eq $false -and $sourceItem.Versions.Count -eq 0) {
            continue
        }
        $targetField = $targetItem.Fields[$sourceField.Name]
        if ($null -eq $targetField) {
            continue
        }
        $targetItem.Editing.BeginEdit() | Out-Null
        try {
            $targetField.Value = $sourceField.Value
        }
        finally {
            $targetItem.Editing.EndEdit() | Out-Null
        }
    }
}

function Resolve-TargetTemplate {
    param ([Sitecore.Data.Items.Item]$sourceItem)
    if ($null -eq $sourceItem.TemplateID -or $sourceItem.TemplateID.IsNull) {
        throw "TemplateID not resolved for item: $($sourceItem.Paths.FullPath)"
    }
    $templateItem = Get-Item -Path "master:/sitecore/templates" -ID $sourceItem.TemplateID
    if ($null -eq $templateItem) {
        throw "Template item not found for item: $($sourceItem.Paths.FullPath)"
    }
    $sourceTemplatePath = $templateItem.Paths.FullPath
    if ($sourceTemplatePath.StartsWith($sourceTemplateRoot)) {
        return $sourceTemplatePath.Replace($sourceTemplateRoot, $targetTemplateRoot)
    }
    return $sourceTemplatePath
}

function Copy-PageStructure {
    param ([Sitecore.Data.Items.Item]$sourceItem, [Sitecore.Data.Items.Item]$targetParent)
    $targetTemplate = Resolve-TargetTemplate $sourceItem
    $newItem = New-Item -Parent $targetParent -Name $sourceItem.Name -ItemType $targetTemplate
    Copy-FieldsByName -sourceItem $sourceItem -targetItem $newItem
    Write-Host $newItem.Paths.FullPath
    foreach ($child in $sourceItem.Children) {
        Copy-PageStructure -sourceItem $child -targetParent $newItem
    }
}

$sourceRootItem = Get-Item $sourceRoot
$targetRootItem = Get-Item $targetRoot

foreach ($child in $sourceRootItem.Children) {
    Copy-PageStructure -sourceItem $child -targetParent $targetRootItem
}

Write-Host "Finished."

#################################################################################################################################

$sourcePath = "master:/sitecore/content/Configuration/Archived Pages"
$targetPath = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data"

$sourceRootItem = Get-Item -Path $sourcePath
$targetParent = Get-Item -Path $targetPath

$targetRoot = New-Item -Parent $targetParent -Name "Archived Pages" -ItemType $sourceRootItem.TemplateID

foreach ($child in $sourceRootItem.Children) {
    Copy-PageStructure -sourceItem $child -targetParent $targetRoot
}

Write-Host "Archived Pages migrated as headless."
