
# version using Partial Designs and Page Designs...

# TODO: multiplicate when there are PRs

# $sourceRoot = "/sitecore/content/Home"
# $targetRoot = "/sitecore/content/HEADLESS_TENANT/HeadlessSite"
# $sourceRenderingRoot = "/sitecore/layout/Renderings/CE"
# $targetRenderingRoot = "/sitecore/layout/Renderings/Project/HEADLESS_TENANT"
# $sourceConfigRoot = "/sitecore/content/Configuration"
# $targetConfigRoot = "$targetRoot/Data/Configuration"
# $targetHomeRoot = "$targetRoot/Home"
# $partialDesignRoot = "$targetRoot/Presentation/Partial Designs"
# $pageDesignRoot    = "$targetRoot/Presentation/Page Designs"
# $pageDesignTemplate = "/sitecore/templates/Foundation/JSS Experience Accelerator/Presentation/Page Design"
# $partialDesignTemplate = "/sitecore/templates/Foundation/JSS Experience Accelerator/Presentation/Partial Design"

# $renderingIdMap = @{}
# Get-ChildItem "master:$sourceRenderingRoot" -Recurse | Where-Object { -not $_.TemplateName.EndsWith("Folder") } | ForEach-Object {
#     $old = $_
#     $newPath = $old.Paths.FullPath -replace [regex]::Escape($sourceRenderingRoot), $targetRenderingRoot
#     if (Test-Path "master:$newPath") {
#         $new = Get-Item "master:$newPath"
#         $renderingIdMap[$old.ID.ToString()] = $new.ID.ToString()
#     } else {
#         Write-Host "Not found: $newPath"
#     }
# }
# $datasourceIdMap = @{}
# Get-ChildItem "master:$sourceConfigRoot" -Recurse | Where-Object { -not $_.TemplateName.EndsWith("Folder") } | ForEach-Object {
#     $src = $_
#     $rel = $src.Paths.FullPath.Substring($sourceConfigRoot.Length)
#     $dstPath = "$targetConfigRoot$rel"
#     if (Test-Path "master:$dstPath") {
#         $dst = Get-Item "master:$dstPath"
#         $datasourceIdMap[$src.ID.ToString()] = $dst.ID.ToString()
#     }
# }
# Get-ChildItem "master:$sourceRoot" -Recurse | ForEach-Object {
#     $srcPage = $_
#     $relPage = $srcPage.Paths.FullPath.Substring($sourceRoot.Length)
#     $dstPagePath = "$targetHomeRoot$relPage"
#     if (-not (Test-Path "master:$dstPagePath")) {
#         return
#     }
#     $dstPage = Get-Item "master:$dstPagePath"
#     Get-ChildItem $srcPage.Paths.FullPath | Where-Object { -not $_.TemplateName.EndsWith("Folder") } | ForEach-Object {
#         $srcDs = $_
#         $dstDsPath = "$($dstPage.Paths.FullPath)/$($srcDs.Name)"
#         if (Test-Path "master:$dstDsPath") {
#             $dstDs = Get-Item "master:$dstDsPath"
#             $datasourceIdMap[$srcDs.ID.ToString()] = $dstDs.ID.ToString()
#         }
#     }
# }
# # PARTIAL DESIGNS
# $itemsToProcess = @()
# $itemsToProcess += Get-Item "master:$sourceRoot"
# $itemsToProcess += Get-ChildItem -Path "master:$sourceRoot" -Recurse
# $itemsToProcess |
# Where-Object {
#     ($_.Fields["__Renderings"] -and $_.Fields["__Renderings"].Value -ne "") -or
#     ($_.Fields["__Final Renderings"] -and $_.Fields["__Final Renderings"].Value -ne "")
# } | ForEach-Object {
#     $srcPage = $_
#     $relativePath = $srcPage.Paths.FullPath.Replace($sourceRoot, "").Trim("/")
#     $pdName = $relativePath -replace "/", " - "
#     $pdPath = "$partialDesignRoot/$pdName"
#     try {
#         New-Item -Path "master:$partialDesignRoot" -Name $pdName -ItemType $partialDesignTemplate | Out-Null
#     } catch {}
#     $pdItem = Get-Item "master:$pdPath"
#     foreach ($fieldName in @("__Renderings", "__Final Renderings")) {
#         if (-not $srcPage.Fields[$fieldName] -or $srcPage.Fields[$fieldName].Value -eq "") {
#             continue
#         }
#         [xml]$xml = $srcPage.Fields[$fieldName].Value
#         $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
#         $ns.AddNamespace("s", "s")
#         $xml.SelectNodes("//r", $ns) | ForEach-Object {
#             $r = $_
#             if ($r.HasAttribute("s:id")) {
#                 $rid = $r.GetAttribute("s:id")
#                 if ($renderingIdMap.ContainsKey($rid)) {
#                     $r.SetAttribute("s:id", $renderingIdMap[$rid])
#                 } else {
#                     $r.ParentNode.RemoveChild($r) | Out-Null
#                     return
#                 }
#             }
#             if ($r.HasAttribute("s:ds")) {
#                 $ds = $r.GetAttribute("s:ds")
#                 if ($datasourceIdMap.ContainsKey($ds)) {
#                     $r.SetAttribute("s:ds", $datasourceIdMap[$ds])
#                 }
#             }
#             if ($r.HasAttribute("s:ph")) {
#                 $ph = $r.GetAttribute("s:ph")
#                 if ([string]::IsNullOrWhiteSpace($ph)) {
#                     $r.SetAttribute("s:ph", "headless-main")
#                 } elseif ($ph.StartsWith("/")) {
#                     $r.SetAttribute("s:ph", "headless-main$ph")
#                 } else {
#                     $r.SetAttribute("s:ph", "headless-main/$ph")
#                 }
#             }
#         }
#         $xml.SelectNodes("//rls") | ForEach-Object {
#             $_.ParentNode.RemoveChild($_) | Out-Null
#         }
#         $pdItem.Editing.BeginEdit() | Out-Null
#         $pdItem.Fields[$fieldName].Value = $xml.OuterXml
#         $pdItem.Editing.EndEdit() | Out-Null
#     }
# }
# Write-Host "Finished Partial Designs"
# # PAGE DESIGNS
# Get-ChildItem -Path "master:$partialDesignRoot" | ForEach-Object {
#     $pageDesignItem = $_
#     $pageDesignPath = "$pageDesignRoot/$($pageDesignItem.Name)"
#     New-Item -Path "master:$pageDesignRoot" -Name $pageDesignItem.Name -ItemType $pageDesignTemplate | Out-Null
#     $pageDesign = Get-Item "master:$pageDesignPath"
#     $field = $pageDesign.Fields["Partial Designs"]
#     $existing = @()
#     if ($field.Value) {
#         $existing = $field.Value -split "\|"
#     }
#     $merged = ($existing + $pdItem.ID.ToString()) | Select-Object -Unique
#     $pageDesign.Editing.BeginEdit() | Out-Null
#     $field.Value = ($merged -join "|")
#     $pageDesign.Editing.EndEdit() | Out-Null
# }
# Write-Host "Finished Page Designs"
# # PAGES
# Get-ChildItem -Path "master:$sourceRoot" -Recurse | Where-Object { $_.Fields["__Renderings"] -and $_.Fields["__Renderings"].Value -ne "" } | ForEach-Object {
#     $srcPage = $_
#     $relativePath = $srcPage.Paths.FullPath.Replace($sourceRoot, "")
#     $targetPagePath = "$targetHomeRoot$relativePath"
#     if (-not (Test-Path "master:$targetPagePath")) {
#         Write-Host "Not found: Page Designs $targetPagePath"
#         return
#     }
#     $pdName = ($relativePath.Trim("/") -replace "/", " - ")
#     $pageDesignPath = "$pageDesignRoot/$pdName"
#     if (-not (Test-Path "master:$pageDesignPath")) {
#         Write-Host "Not found: $pageDesignPath"
#         return
#     }
#     $targetPage = Get-Item "master:$targetPagePath"
#     $pageDesign = Get-Item "master:$pageDesignPath"
#     $field = $targetPage.Fields["Page Design"]
#     if ($field) {  # skips items that are not pages
#         $targetPage.Editing.BeginEdit() | Out-Null
#         $field.Value = $pageDesign.ID.ToString()
#         $targetPage.Editing.EndEdit() | Out-Null
#     }
# }
# Write-Host "Finished Pages"
