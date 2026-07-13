#################################################################################################################################
##
##  This script:
##    -adds the field values of the Standard Values items
##    -adds Insert Options
##    -adds Workflows
##    -ignores broken links (validation rules)
##
#################################################################################################################################

$srcRoot = "/sitecore/templates/CE"
$dstRoot = "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"
$brokenValidationIds = @(
    "{8D304959-8A52-4CCA-A8AD-653FEA908B4B}",
    "{148F210F-AFEE-441B-A000-A6A931FFFE72}",
    "{FB57F290-F2DA-45C2-BA83-D0331ED4F0FF}",
    "{02048BF2-DFB0-4364-B70C-4B0441BE1F84}",
    "{EF55BA88-688D-4B70-B08F-A5F030BF6AEC}",
    "{ED72F8B2-949F-46FA-835D-97E2B2A8631B}",
    "{2DC87168-C9E8-45C8-97BD-67FF6268E5D5}",
    "{74EC08BF-4AB3-4BE8-8F1E-088AFE7168C4}"
) | ForEach-Object { $_.ToUpper() }

function Filter-ValidationIds {
    param($value)
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $null
    }
    return (($value -split "\|") | Where-Object { $brokenValidationIds -notcontains $_.ToUpper() }) -join "|"
}
# map CE template name -> Project template item
$dstTplByName = @{}
Get-ChildItem $dstRoot -Recurse | Where-Object { $_.TemplateName -eq "Template" } | ForEach-Object {
    $dstTplByName[$_.Name] = $_
}
# map Project template name -> its __Standard Values
$dstSVByTemplate = @{}
Get-ChildItem $dstRoot -Recurse | Where-Object { $_.Name -eq "__Standard Values" } | ForEach-Object {
    $dstSVByTemplate[$_.Parent.Name] = $_
}
Get-ChildItem $srcRoot -Recurse | Where-Object { $_.Name -eq "__Standard Values" } | ForEach-Object {
    $srcSV = $_
    $tplName = $srcSV.Parent.Name
    if (-not $dstSVByTemplate.ContainsKey($tplName)) {
        return
    }
    $dstSV = $dstSVByTemplate[$tplName]
    $dstSV.Editing.BeginEdit() | Out-Null
    try {
        # copy normal fields
        foreach ($f in $srcSV.Fields) {
            if (-not $f.Value) {
                continue
            }
            $isWorkflow = ($f.Name -like "__Workflow*")
            if (-not $isWorkflow -and $f.Name -like "__*") {
                continue
            }
            if (-not $dstSV.Fields[$f.Name]) {
                continue
            }
            if ($validationFieldNames -contains $f.Name) {
                $filtered = Filter-ValidationIds $f.Value
                if (-not $filtered) {
                    continue
                }
                $dstSV.Fields[$f.Name].Value = $filtered
            } else {
                $dstSV.Fields[$f.Name].Value = $f.Value
            }
        }
        # remap Insert Options / Masters
        foreach ($n in "__Insert Options","__Masters") {
            $vals = $srcSV.Fields[$n].Value -split "\|" | Where-Object { $_ }
            if (-not $vals) {
                continue
            }
            $newIds = @()
            foreach ($id in $vals) {
                $srcTpl = Get-Item ("master:" + $id) -ErrorAction SilentlyContinue
                if (-not $srcTpl) {
                    continue
                }
                if ($srcTpl.Paths.FullPath -like "/sitecore/templates/CE/*" -and
                    $dstTplByName.ContainsKey($srcTpl.Name)) {
                    # custom template → remap
                    $newIds += $dstTplByName[$srcTpl.Name].ID.ToString()
                } else {
                    # system / non-custom → keep
                    $newIds += $id
                }
            }
            if ($newIds.Count -gt 0) {
                $dstSV.Fields[$n].Value = ($newIds | Select-Object -Unique) -join "|"
            }
        }
    }
    finally {
        $dstSV.Editing.EndEdit() | Out-Null
    }
}
