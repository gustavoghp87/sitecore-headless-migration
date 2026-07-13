#################################################################################################################################
##
##  This script:
##    -deletes some specific fields
##
#################################################################################################################################

# CLEAN UP PAGE LAYOUTS
$pages = @(
    "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates",
    "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home",
    "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Archived Pages"
)
$items = @()
foreach ($root in $pages) {
    $items += Get-Item "master:$root" -ErrorAction SilentlyContinue
    $items += Get-ChildItem "master:$root" -Recurse -ErrorAction SilentlyContinue
}
foreach ($item in $items) {
    $sharedField = $item.Fields["__Renderings"]
    $finalField  = $item.Fields["__Final Renderings"]
    $needsEdit = $false
    if ($sharedField -and -not [string]::IsNullOrWhiteSpace($sharedField.Value)) {
        $needsEdit = $true
    }
    if ($finalField -and -not [string]::IsNullOrWhiteSpace($finalField.Value)) {
        $needsEdit = $true
    }
    if (-not $needsEdit) {
        continue
    }
    $item.Editing.BeginEdit() | Out-Null
    if ($sharedField) {
        $item.Fields["__Renderings"].Value = ""
    }
    if ($finalField) {
        $item.Fields["__Final Renderings"].Value = ""
    }
    $item.Editing.EndEdit() | Out-Null
}
Write-Host "Finished clearing layout fields."

# CLEAN UP PLACEHOLDERS FIELD (RENDERINGS)
$items = Get-ChildItem -Path "master:/sitecore/layout/Renderings/Project/HEADLESS_TENANT" -Recurse
foreach ($item in $items) {
    if ($item.Name -like "Testing Rendering -*") {
        continue
    }
    if ($item.Fields["Placeholders"]) {
        if (![string]::IsNullOrWhiteSpace($item["Placeholders"])) {
            Write-Host "Clearing Placeholders field on: $($item.Paths.FullPath)"
            $item.Editing.BeginEdit() | Out-Null
            $item["Placeholders"] = ""
            $item.Editing.EndEdit() | Out-Null
        }
    }
}
Write-Host "Finished clearing Placeholders fields."

# CLEAN UP PAGE DESIGN FIELD
$pages = @(
    "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home",
    "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Archived Pages"
)
$items = @()
foreach ($root in $pages) {
    $items += Get-Item "master:$root" -ErrorAction SilentlyContinue
    $items += Get-ChildItem "master:$root" -Recurse -ErrorAction SilentlyContinue
}
$items += $homeItem
$items += $homeChildren
$items | ForEach-Object {
    if ($null -ne $_.Fields["Page Design"]) {
        $_.Editing.BeginEdit() | Out-Null
        $_.Fields["Page Design"].Value = ""
        $_.Editing.EndEdit() | Out-Null
    }
}
Write-Host "Removed Page Design from Pages."
