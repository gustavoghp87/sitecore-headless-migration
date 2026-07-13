#################################################################################################################################
##
##  This script:
##    -adjusts references in templates (lists) to Configuration folders in the new templates
##    -adjusts Media Library references in the new templates
##    -adjust references to /sitecore/templates/System/Forms/BP Prefilled Data Item in new templates
##
#################################################################################################################################

# TODO: "/sitecore/templates/System/Forms/BP Prefilled Data Item" to "/sitecore/Forms/System/Forms/CE - BP Prefilled Data"

$templatesRoot = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"

function Resolve-TargetItem {
    param($path)
    if ($path -like "/sitecore/content/Configuration*") {
        $rel = $path.Substring("/sitecore/content/Configuration".Length)
        return Get-Item "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Configuration$rel" -ErrorAction SilentlyContinue
    }
    if ($path -like "/sitecore/media library/CE*") {
        $rel = $path.Substring("/sitecore/media library/CE".Length)
        return Get-Item "/sitecore/media library/Project/HEADLESS_TENANT$rel" -ErrorAction SilentlyContinue
    }
    return $null
}

Get-ChildItem $templatesRoot -Recurse | ForEach-Object {
    $item = $_
    $item.Editing.BeginEdit() | Out-Null
    foreach ($f in $item.Fields) {
        if ($f.Name -like "__*") {
            continue
        }
        if ([string]::IsNullOrWhiteSpace($f.Value)) {
            continue
        }
        $values = $f.Value -split "\|"
        $newValues = @()
        foreach ($v in $values) {
            if ($v.StartsWith("{")) {
                $newValues += $v
                continue
            }
            $target = Resolve-TargetItem $v
            if ($target) {
                $newValues += $target.ID.ToString()
            } else {
                $newValues += $v
            }
        }
        $item.Fields[$f.ID].Value = ($newValues -join "|")
    }
    $item.Editing.EndEdit() | Out-Null
}
