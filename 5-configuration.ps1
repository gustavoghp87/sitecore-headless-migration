1################################################################################################################################
##
##  This script:
##    -creates the "Data/Configuration" folder
##    -copies all the content of Configuration with fields, using the new templates
##    -skips "Archived Pages" folder, which be copied in "Data/" using other script
##
#################################################################################################################################

# TODO: check references to forms

$mvcConfig = "master:/sitecore/content/Configuration"
$targetParent = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data"
$targetRootPath = "$targetParent/Configuration"
$folderTemplate = "/sitecore/templates/Common/Folder"
$archivedPagesFolder = "/sitecore/content/Configuration/Archived Pages"
$mvcTemplatesFolder = "/sitecore/templates/CE"
$headlessTemplatesFolder = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"

function Get-TargetTemplatePath {
    param($sourceItem)
    $sourceTemplate = Get-Item ("master:" + $sourceItem.TemplateID)
    $sourcePath = $sourceTemplate.Paths.FullPath
    if ($sourcePath -like "$mvcTemplatesFolder/*") {
        $targetPath = $sourcePath -replace "^$mvcTemplatesFolder", $headlessTemplatesFolder
        if (Test-Path ("master:" + $targetPath)) {
            return $targetPath
        }
    }
    return $sourcePath
}

function Copy-ItemRecursive {
    param($sourceItem, $targetParentPath)
    $targetTemplatePath = Get-TargetTemplatePath $sourceItem
    $newItem = New-Item -Path $targetParentPath -Name $sourceItem.Name -ItemType $targetTemplatePath
    $newItem.Editing.BeginEdit() | Out-Null
    foreach ($field in $sourceItem.Fields) {
        if ($field.Name -notlike "__*" -or $field.Name -like "__Workflow*" ) {
            if ($newItem.Fields[$field.Name]) {
                $newItem.Fields[$field.Name].Value = $field.Value
            }
        }
    }
    $newItem.Editing.EndEdit() | Out-Null
    foreach ($child in $sourceItem.GetChildren()) {
        Copy-ItemRecursive $child $newItem.Paths.FullPath
    }
}

New-Item -Path $targetParent -Name "Configuration" -ItemType $folderTemplate | Out-Null
$sourceRoot = Get-Item $mvcConfig
foreach ($child in $sourceRoot.GetChildren()) {
    if ($child.Paths.FullPath -eq $archivedPagesFolder) {
        Write-Host "Skipping archived pages folder: $($child.Paths.FullPath)"
        continue
    }
    if ($child.Name -eq "Redirects") {
        Copy-ItemRecursive $child $targetParent
    } else {
        Copy-ItemRecursive $child $targetRootPath
    }
}
