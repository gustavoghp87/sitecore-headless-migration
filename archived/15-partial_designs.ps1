#################################################################################################################################
##
##  This script:
##    -creates a Partial Design for every rendering and subfolders
##
#################################################################################################################################

# $renderingsRoot = "master:/sitecore/layout/Renderings/Project/HEADLESS_TENANT"
# $partialDesignsRoot = "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Partial Designs"
# $partialDesignTemplate = "/sitecore/templates/Foundation/JSS Experience Accelerator/Presentation/Partial Design"
# $partialDesignFolderTemplate = "/sitecore/templates/Project/HEADLESS_TENANT/Partial Design Folder"

# function Ensure-Folder {
#     param ([Sitecore.Data.Items.Item]$parent, [string]$name, [Sitecore.Data.Items.Item]$sourceFolder)
#     $existing = $parent.Children | Where-Object { $_.Name -eq $name }
#     if ($existing) {
#         return $existing
#     }
#     New-Item -Parent $parent -Name $name -ItemType $partialDesignFolderTemplate
# }

# function Copy-Structure {
#     param ([Sitecore.Data.Items.Item]$sourceItem, [Sitecore.Data.Items.Item]$targetParent)
#     $isFolder = $sourceItem.TemplateName -like "*Folder*"
#     if ($isFolder) {
#         $newParent = Ensure-Folder -parent $targetParent -name $sourceItem.Name -sourceFolder $sourceItem
#         foreach ($child in $sourceItem.Children) {
#             Copy-Structure -sourceItem $child -targetParent $newParent
#         }
#     } else {
#         if (-not ($targetParent.Children | Where-Object { $_.Name -eq $sourceItem.Name })) {
#             New-Item -Parent $targetParent -Name $sourceItem.Name -ItemType $partialDesignTemplate
#         }
#     }
# }

# $renderingsRootItem = Get-Item $renderingsRoot
# $partialDesignsRootItem = Get-Item $partialDesignsRoot

# foreach ($child in $renderingsRootItem.Children) {
#     Copy-Structure -sourceItem $child -targetParent $partialDesignsRootItem
# }
