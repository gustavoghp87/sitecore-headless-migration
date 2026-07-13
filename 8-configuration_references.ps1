#################################################################################################################################
##
##  This script:
##    -adjusts references to Media Library in the new Configuration folder
##
#################################################################################################################################

$configRoot = "/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data/Configuration"

Get-ChildItem $configRoot -Recurse | ForEach-Object {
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
            if ($v -like "/sitecore/media library/*") {
                $target = Get-Item $v -ErrorAction SilentlyContinue
                if ($target) {
                    $newValues += $target.ID.ToString()
                    continue
                }
            }
            $newValues += $v
        }
        $item.Fields[$f.ID].Value = ($newValues -join "|")
    }
    $item.Editing.EndEdit() | Out-Null
}
