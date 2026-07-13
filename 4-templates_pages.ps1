
#################################################################################################################################
##
##  This script:
##    -adds inheritance "SXA + Headless" to page templates
##      changing the base template of "Open Template Base" for the SXA Headless page template
##
#################################################################################################################################

$target = Get-Item "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates/Pages/Base Templates/Open Template/Open Template Base"
$headlessPageTemplate = Get-Item "/sitecore/templates/Project/HEADLESS_TENANT/Page"
$target.Editing.BeginEdit() | Out-Null
$existing = $target.Fields["__Base template"].Value -split "\|"
$baseId = $headlessPageTemplate.ID.ToString()
if ($existing -notcontains $baseId) {
    $target.Fields["__Base template"].Value = (($existing + $baseId) | Select-Object -Unique) -join "|"
}
$target.Editing.EndEdit() | Out-Null
