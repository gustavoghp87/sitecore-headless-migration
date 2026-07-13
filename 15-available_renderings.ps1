#################################################################################################################################
##
##  This script:
##    -creates "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Available Renderings/CE Renderings"
##    -adds headless renderings to "Renderings" field
##
#################################################################################################################################

# TODO: add "/sitecore/layout/Renderings/Foundation/Headless Services/form"

$availableRoot = "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Available Renderings"
$itemName = "CE Renderings"
$templatePath = "/sitecore/templates/Foundation/Experience Accelerator/Presentation/Available Renderings/Available Renderings"
$renderingsRoot = "/sitecore/layout/Renderings/Project/HEADLESS_TENANT"

New-Item -Path "master:$availableRoot" -Name $itemName -ItemType $templatePath | Out-Null
$renderingIds = Get-ChildItem "master:$renderingsRoot" -Recurse | Where-Object { -not $_.TemplateName.EndsWith("Folder") } | ForEach-Object { $_.ID.ToString() }
$renderingsValue = ($renderingIds -join "|")
$item = Get-Item "master:$availableRoot/$itemName"
$item.Editing.BeginEdit() | Out-Null
$item.Fields["Renderings"].Value = $renderingsValue
$item.Editing.EndEdit() | Out-Null

Write-Host "Finished Available Renderings setup."
