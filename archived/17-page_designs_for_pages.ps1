#################################################################################################################################
##
##  This script:
##    -assigns each Page Design to its respective page
##
#################################################################################################################################

# $siteHome = Get-Item "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home"
# $pageDesignRoot = Get-Item "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Presentation/Page Designs"
# $pageBaseTemplate = Get-Item "master:/sitecore/templates/Project/HEADLESS_TENANT/Page"

# function Is-Page($item) {
#     if ($item.TemplateID -eq $pageBaseTemplate.ID) {
#         return $true
#     }
#     return $item.Template.GetBaseTemplates() | Where-Object {
#         $_.ID -eq $pageBaseTemplate.ID
#     }
# }

# function Get-PageDesignForPage($page) {
#     $relativePath = $page.Paths.FullPath.Substring($siteHome.Paths.FullPath.Length)
#     if ([string]::IsNullOrEmpty($relativePath)) {
#         return Get-ChildItem "master:$($pageDesignRoot.Paths.FullPath)" | Where-Object { $_.Name -eq $page.Name }
#     }
#     $parentPath = "master:$($pageDesignRoot.Paths.FullPath)$relativePath"
#     return Get-Item "$parentPath/$($page.Name)"
# }

# function Process-Item {
#     param ([Sitecore.Data.Items.Item]$Item)
#     if (Is-Page $Item) {
#         $pageDesign = Get-PageDesignForPage $Item
#         if ($pageDesign) {
#             $Item.Editing.BeginEdit() | Out-Null
#             $Item["Page Design"] = $pageDesign.ID.ToString()
#             $Item.Editing.EndEdit() | Out-Null
#         }
#     }
#     foreach ($child in $Item.Children) {
#         Process-Item $child
#     }
# }

# Process-Item $siteHome
