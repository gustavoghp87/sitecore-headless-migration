#################################################################################################################################
##
##  This script:
##    -creates the "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates" folder
##    -copies every raw template in /sitecore/templates/CE (without inheritence) (ignores "/sitecore/templates/CE/Forms" TODO)
##    -copies Standard Values with values
##    -copies subfolders
##
#################################################################################################################################
$mvcTemplatesFolder = "/sitecore/templates/CE"
$headlessTemplatesFolder = "/sitecore/templates/Project/HEADLESS_TENANT"
$templateFolderPath = "/sitecore/templates/System/Templates/Template Folder"
# $formsFolder = "/sitecore/templates/CE/Forms"  to be skipped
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

function SystemTemplateFor($item) {
    switch ($item.TemplateID.ToString()) {
        "{A87A00B1-E6DB-45AB-8B54-636FEC3B5523}" { "/sitecore/templates/System/Templates/Template Folder" }  # common folder
        "{0437FEE2-44C9-46A6-ABE9-28858D9FEE8C}" { "/sitecore/templates/System/Templates/Template Folder" }  # templates folder
        "{AB86861A-6030-46C5-B394-E8F99E8B87DB}" { "/sitecore/templates/System/Templates/Template" }
        "{E269FBB5-3750-427A-9149-7AA950B49301}" { "/sitecore/templates/System/Templates/Template Section" }
        "{455A3E98-A627-4B40-8035-E683A0331AC7}" { "/sitecore/templates/System/Templates/Template Field" }
    }
}

function CopyTree {
    param($src, $dstParent)
    if ($src.Name -eq "__Standard Values") {
        return
    }
    $sysTemplate = SystemTemplateFor $src
    $dst = New-Item -Parent $dstParent -Name $src.Name -ItemType $sysTemplate
    $dst.Editing.BeginEdit() | Out-Null
    if ($src.Fields["__Sortorder"].Value) {
        $dst.Fields["__Sortorder"].Value = $src.Fields["__Sortorder"].Value
    }
    if ($src.Fields["__Icon"].Value) {
        $dst.Fields["__Icon"].Value = $src.Fields["__Icon"].Value
    }
    if ($dst.TemplateName -eq "Template") {
        foreach ($n in "__Long description","__Short description","__Help link") {
            if ($src.Fields[$n].Value) {
                $dst.Fields[$n].Value = $src.Fields[$n].Value
            }
        }
        $bases = $src.Fields["__Base template"].Value -split "\|"
        $keep = @()
        foreach ($b in $bases) {
            $bt = Get-Item ("master:" + $b)
            if ($bt.Paths.FullPath -notlike "$mvcTemplatesFolder/*") {
                $keep += $b
            }
        }
        if ($keep.Count -gt 0) {
            $dst.Fields["__Base template"].Value = ($keep -join "|")
        }
        $srcSV = Get-Item "$($src.Paths.FullPath)/__Standard Values" -ErrorAction SilentlyContinue
        if ($srcSV) {
            $dstSV = New-Item -Parent $dst -Name "__Standard Values" -ItemType $dst.ID
            $dstSV.Editing.BeginEdit() | Out-Null
            foreach ($f in $srcSV.Fields) {
                if ($f.Name -notlike "__*" -and $f.Value) {
                    $dstSV.Fields[$f.ID].Value = $f.Value
                }
            }
            $dstSV.Editing.EndEdit() | Out-Null
        }
    }
    if ($dst.TemplateName -eq "Template Field") {
        foreach ($f in $src.Fields) {
            if ($f.Name -notlike "__*" -and $f.Value) {
                $filtered = Filter-ValidationIds $f.Value
                if ($filtered) {
                    $dst.Fields[$f.ID].Value = $filtered
                }
            }
        }
        if ($src.Fields["__Sortorder"].Value) {
            $dst.Fields["__Sortorder"].Value = $src.Fields["__Sortorder"].Value
        }
    }
    $dst.Editing.EndEdit() | Out-Null
    foreach ($c in $src.Children) {
        CopyTree $c $dst
    }
}

$sourceRoot = Get-Item "/sitecore/templates/CE"
$targetRootItem = New-Item -Path $headlessTemplatesFolder -Name "Custom Templates" -ItemType $templateFolderPath

foreach ($c in $sourceRoot.Children) {
    CopyTree $c $targetRootItem
}
