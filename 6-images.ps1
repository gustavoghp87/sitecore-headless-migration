#################################################################################################################################
##
##  This script:
##    -copies all custom content from the Media Library into the SXA Headless tenant
##
#################################################################################################################################

$sourceRoot = Get-Item "/sitecore/media library/CE"
$targetRoot = Get-Item "/sitecore/media library/Project/HEADLESS_TENANT/shared"  # created by wizard

function Copy-MediaItem {
    param([Sitecore.Data.Items.Item]$source, [Sitecore.Data.Items.Item]$targetParent)
    if ($targetParent.Children[$source.Name]) {
        $target = $targetParent.Children[$source.Name]
    } else {
        $target = New-Item -Parent $targetParent -Name $source.Name -ItemType $source.TemplateID
    }
    $target.Editing.BeginEdit() | Out-Null
    foreach ($field in $source.Fields) {
        if ($field.Name -notlike "__*" -or $field.Name -eq "__Blob") {
            $target.Fields[$field.ID].Value = $field.Value
        }
    }
    $target.Editing.EndEdit() | Out-Null
    foreach ($child in $source.Children) {
        Copy-MediaItem -source $child -targetParent $target
    }
}

foreach ($child in $sourceRoot.Children) {
    Copy-MediaItem -source $child -targetParent $targetRoot
}
