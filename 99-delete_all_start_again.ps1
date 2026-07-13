#################################################################################################################################
##
##  This script:
##    -removes all items created by any of the previous scripts, returning the sxa headless site to its starting point
##    -(each script requires the previous ones)
##
#################################################################################################################################

# DELETE PAGES
$homePath = "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home"
Get-ChildItem -Path $homePath | ForEach-Object {
    Remove-Item -Path ("master:" + $_.Paths.FullPath) -Recurse -Force
}
Write-Host "Deleted Pages."

# DELETE ARCHIVED PAGES
$archivedPagesPath = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Archived Pages"
Remove-Item -Path $archivedPagesPath -Recurse -Force
Write-Host "Deleted Archived Pages."

# DELETE FORMS
# 1) ROLLBACK CORE CUSTOM HEADLESS
$coreBase = "core:/sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design/PageSettings"
$designPath = "core:/sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design"
$designItem = Get-Item $designPath
$expander = Get-Item "$coreBase/ExpanderCustomHeadlessCE" -ErrorAction SilentlyContinue
$draggable = Get-Item "$coreBase/DraggableCustomHeadlessCE" -ErrorAction SilentlyContinue
if ($designItem -and $designItem["__Renderings"]) {
    $layout = $designItem["__Renderings"]
    $layout = [regex]::Replace($layout, "<r[^>]*s:par='[^']*Id=ExpanderCustomHeadlessCE[^']*'[^>]*/>", "", "IgnoreCase")
    $layout = [regex]::Replace($layout, "<r[^>]*s:par='[^']*Id=DraggableCustomHeadlessCE[^']*'[^>]*/>", "", "IgnoreCase")
    $designItem.Editing.BeginEdit() | Out-Null
    $designItem["__Renderings"] = $layout
    $designItem.Editing.EndEdit() | Out-Null
}
if ($draggable) {
    Remove-Item $draggable -Recurse -Force
}
if ($expander) {
    Remove-Item $expander -Recurse -Force
}
# 2) DELETE FOLDER
$formsPath = "master:/sitecore/Forms/Project"
Remove-Item -Path $formsPath -Recurse -Force
Write-Host "Deleted /sitecore/Forms/Project and all children."

# DELETE CONFIGURATION
$configPath = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Configuration"
Remove-Item -Path $configPath -Recurse -Force
Write-Host "Deleted /Data/Configuration folder."

# DELETE PAGE DESIGNS
$pageDesignsPath = "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Page Designs"
Get-ChildItem -Path $pageDesignsPath | Where-Object { $_.Name -notlike "Testing Page Design*" } | ForEach-Object {
    Remove-Item -Path $_.FullPath -Recurse -Force
}
Write-Host "Deleted Page Designs."

# DELETE PARTIAL DESIGNS
$partialDesignsPath = "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Partial Designs"
Get-ChildItem -Path $partialDesignsPath | Where-Object { $_.Name -notlike "Testing Partial Design*" } | ForEach-Object {
    Remove-Item -Path $_.FullPath -Recurse -Force
}
Write-Host "Deleted Partial Designs."

# DELETE PLACEHOLDER SETTINGS
$root = "/sitecore/layout/Placeholder Settings/Project/HEADLESS_TENANT"
Get-ChildItem "master:$root" | Where-Object { -not $_.Name.StartsWith("Testing ") } | ForEach-Object {
    Remove-Item $_.ItemPath -Recurse -Force
}
Write-Host "Deleted Placeholder Settings."

# DELETE RENDERINGS
$renderingsPath = "/sitecore/layout/Renderings/Project/HEADLESS_TENANT"
Get-ChildItem -Path $renderingsPath | Where-Object { $_.Name -notlike "Testing Rendering -*" } | ForEach-Object {
    Remove-Item -Path $_.FullPath -Recurse -Force
}
Write-Host "Deleted Renderings."

# DELETE TEMPLATES
$customTemplatesPath = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"
Remove-Item -Path $customTemplatesPath -Recurse -Force
Write-Host "Deleted Templates."

# DELETE MEDIA LIBRARY
$mediaLibraryPath = "master:/sitecore/media library/Project/HEADLESS_TENANT/shared"
Get-ChildItem -Path $mediaLibraryPath | ForEach-Object {
    Remove-Item -Path $_.Paths.FullPath -Recurse -Force
}
Write-Host "Cleared Media Library 'shared' children."
