#################################################################################################################################
##
##  This script:
##    -creates renderings using the "Json Rendering" template
##    -creates organizational subfolders
##
#################################################################################################################################

$sourceRoot = "master:/sitecore/layout/Renderings/CE"
$targetRoot = "master:/sitecore/layout/Renderings/Project/HEADLESS_TENANT"
$jsonRenderingTemplate = "/sitecore/templates/Foundation/JavaScript Services/Json Rendering"
$deprecatedRenderings = @(
    "{657DBE5E-AA54-4AEB-8129-B90FD3BE498F}", # BreakingNewsRendering - Deprecated
    "{89FB2638-837E-4BB5-BD55-B1A4C6A20070}", # mainNav - Deprecated
    "{5F7B2E7E-0620-4A8D-A1D1-0C6690FABCF5}", # alertBar - Deprecated
    "{76148E03-6672-4541-98B5-7B4AB4F95C15}"  # CarouselSlide - Deprecated
)

function Copy-RenderingsStructure {
    param ([Sitecore.Data.Items.Item]$sourceItem, [Sitecore.Data.Items.Item]$targetParent)
    if ($deprecatedRenderings -contains $sourceItem.ID.ToString()) {
        Write-Host "Skipped deprecated: $($sourceItem.Paths.FullPath)"
        return
    }
    $isFolder = $sourceItem.TemplateName -like "*Folder*"
    if ($isFolder) {
        $newItem = New-Item -Parent $targetParent -Name $sourceItem.Name -ItemType $sourceItem.TemplateID
    } else {
        $newItem = New-Item -Parent $targetParent -Name $sourceItem.Name -ItemType $jsonRenderingTemplate
    }
    Write-Host "Created: $($newItem.Paths.FullPath)"
    foreach ($child in $sourceItem.Children) {
        Copy-RenderingsStructure -sourceItem $child -targetParent $newItem
    }
}

$sourceRootItem = Get-Item -Path $sourceRoot
$targetRootItem = Get-Item -Path $targetRoot

foreach ($child in $sourceRootItem.Children) {
    Copy-RenderingsStructure -sourceItem $child -targetParent $targetRootItem
}

Write-Host "Rendering structure replication completed."
