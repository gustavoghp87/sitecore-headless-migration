#################################################################################################################################
##
##  This script:
##    -copies error and maintenance pages (with content), remaping custom templates
##
#################################################################################################################################

$sourceRoot = "master:/sitecore/content"
$targetHome = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home"
$oldTemplateRoot = "CE/"
$newTemplateRoot = "Project/HEADLESS_TENANT/Custom Templates/"
$pagesToCopy = @(
    "404-error-page",
    "500-error-page",
    "bill-not-available",
    "maintenance",
    "check-and-report-maintenance",
    "outage-map-maintenance",
    "payments-maintenance"
)

function Copy-ItemWithTemplateRemap {
    param ([Sitecore.Data.Items.Item]$SourceItem, [string]$TargetPath)
    $targetParent = Get-Item $TargetPath
    $templatePath = $SourceItem.Template.FullName
    if ($templatePath.StartsWith($oldTemplateRoot)) {
        $templatePath = $templatePath.Replace($oldTemplateRoot, $newTemplateRoot)
    }
    $templateItem = Get-Item "master:/sitecore/templates/$templatePath"
    write-host $templateItem.Paths.FullPath
    $newItem = New-Item -Path $targetParent.Paths.FullPath -Name $SourceItem.Name -ItemType $templateItem.Paths.FullPath
    $newItem.Editing.BeginEdit() | Out-Null
    foreach ($field in $SourceItem.Fields) {
        if (-not $field.Name.StartsWith("__")) {
            $newItem[$field.Name] = $field.Value
        }
    }
    $newItem["__Icon"] = $SourceItem["__Icon"]
    $newItem.Editing.EndEdit() | Out-Null
    foreach ($child in $SourceItem.GetChildren()) {
        Copy-ItemWithTemplateRemap -SourceItem $child -TargetPath $newItem.Paths.FullPath
    }
}

foreach ($pageName in $pagesToCopy) {
    $sourceItem = Get-Item "$sourceRoot/$pageName"
    if ($null -eq $sourceItem) {
        Write-Warning "Item not found: $pageName"
        continue
    }
    Write-Host "Copying $pageName under Headless Home with template remap"
    Copy-ItemWithTemplateRemap -SourceItem $sourceItem -TargetPath $targetHome
}

Write-Host "Done. Error and maintenance pages copied under Headless Home."
