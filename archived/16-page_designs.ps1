#################################################################################################################################
##
##  This script:
##    -creates a Page Design for each page and subfolders
##
#################################################################################################################################

# $pageDesignTemplate = "/sitecore/templates/Foundation/JSS Experience Accelerator/Presentation/Page Design"
# $pageDesignFolderTemplate = "/sitecore/templates/Project/HEADLESS_TENANT/Page Design Folder"

# $sourceRoot = Get-Item -Path "master:/sitecore/content/Home"
# $targetRoot = Get-Item -Path "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Page Designs"
# $openTemplateWithNav = Get-Item "master:/sitecore/templates/CE/Pages/Base Templates/Open Template/Open Template With Nav"

# function Ensure-Folder {
#     param ([Sitecore.Data.Items.Item]$Parent, [string]$Name)
#     $existing = $Parent.Children | Where-Object { $_.Name -eq $Name }
#     if ($existing) {
#         return $existing
#     }
#     return New-Item -Parent $Parent -Name $Name -ItemType $pageDesignFolderTemplate
# }

# function Process-Item {
#     param ([Sitecore.Data.Items.Item]$SourceItem, [Sitecore.Data.Items.Item]$TargetParent)
#     $isFolder = $SourceItem.TemplateName -match "Folder"
#     foreach ($t in $SourceItem.Template.BaseTemplates) {
#         Write-Host $t.Name
#     }
#     $isPage = $SourceItem.Template.ID -eq $openTemplateWithNav.ID -or ($SourceItem.Template.BaseTemplates | Where-Object {
#         $_.ID -eq $openTemplateWithNav.ID
#     })
#     if ($isFolder) {
#         $newFolder = Ensure-Folder -Parent $TargetParent -Name $SourceItem.Name
#         foreach ($child in $SourceItem.Children) {
#             Process-Item -SourceItem $child -TargetParent $newFolder
#         }
#         return
#     }
#     if ($isPage) {
#         if (-not ($TargetParent.Children | Where-Object { $_.Name -eq $SourceItem.Name })) {
#             New-Item -Parent $TargetParent -Name $SourceItem.Name -ItemType $pageDesignTemplate
#         }
#         return
#     }
# }

# Process-Item -SourceItem $sourceRoot -TargetParent $targetRoot
