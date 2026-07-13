#################################################################################################################################
##
##  This script:
##    -creates "/sitecore/Forms/Project/HEADLESS_TENANT/" folder
##    -copies Forms, templates and custom settings items to "/sitecore/Forms/Project/HEADLESS_TENANT/"
##
#################################################################################################################################

# TODO: fix references to "BP Prefilled Data Item"
# TODO: copy "/sitecore/templates/CE/Forms/Send Mail" as "/sitecore/Forms/Project/HEADLESS_TENANT/Templates/Send Mail"
#  and fix references in "/sitecore/Forms/Project/HEADLESS_TENANT/Datasources/" and "/sitecore/Forms/Project/HEADLESS_TENANT/Settings/"
# TODO: "/sitecore/templates/System/Forms/Label Settings Rich Text"
# TODO: don't use "/sitecore/templates/System/Forms/Submit Action Definition", it's custom
# TODO: maybe everything in "/sitecore/templates/System/Forms/Fields" was customized


# Headless Forms Project Setup Steps
# 1) Create a folder named “Project” under /sitecore/Forms, using the icon applications/32x32/folder_window.png.
# 2) Create a folder named “HEADLESS_TENANT” under Project.
# 3) Create a folder named “Datasources” under HEADLESS_TENANT.
# 4) Create a folder named “Settings” under HEADLESS_TENANT.
# 5) Create a folder named “Templates” under HEADLESS_TENANT.
# 6) Create a folder named “Settings” under HEADLESS_TENANT/Templates.
# 7) Copy /sitecore/templates/System/Forms/BP Prefilled Data Item into /sitecore/Forms/Project/HEADLESS_TENANT/Templates/Settings.
# 8) Create a folder named “Fields” under HEADLESS_TENANT/Templates.
# 9) Copy the following items from /sitecore/templates/System/Forms/Fields/ into HEADLESS_TENANT/Templates/Fields, preserving all fields and children, but excluding Sortorder and unnecessary metadata:
#     CE Checkbox
#     CE Dropdown
#     CE RadioButton
#     CE Four Column Table
#     CE Input
# 10) Create a folder named “Field Types” under HEADLESS_TENANT/Settings.
# 11) Copy the children of /sitecore/system/Settings/Forms/Field Types/CE TFWK into HEADLESS_TENANT/Settings/Field Types.
# 12) Copy the item /sitecore/system/Settings/Forms/Field Types/Basic/CE - Fields Styling into HEADLESS_TENANT/Settings/Field Types.
# 13) Under HEADLESS_TENANT/Settings, create a folder named “E-mail Templates”.
# 14) Copy all children of /sitecore/system/Settings/Forms/E-mail Templates/ into HEADLESS_TENANT/Settings/E-mail Templates, preserving all fields.
# 15) Under HEADLESS_TENANT/Settings, create a folder named “Submit Actions”.
# 16) Copy the following items from /sitecore/system/Settings/Forms/Submit Actions/ into HEADLESS_TENANT/Settings/Submit Actions, preserving all fields except Sortorder:
#     Street Light Outage Report Submit
#     Street Light Outage Search Submit
#     Send Confirmation E-mail
#     Send E-mail
# 17) In the Core database, under /sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design/PageSettings/, create a copy of the item “ExpanderCustomCE” named “ExpanderCustomHeadlessCE”, including all fields except Sortorder. Set the HeaderText field to: “CE - Custom Headless Fields”.
# 18) In the same Core location, create a copy of “DraggableCustomCE” named “DraggableCustomHeadlessCE”, including all fields except Sortorder. Set the StaticData field to the ID of the folder: /sitecore/Forms/Project/HEADLESS_TENANT/Settings/Field Types/CE TFWK.
# 19) In the item /sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design, add the newly created expander and draggable to the existing renderings using their IDs, for example:
#     <r uid="{ID of ExpanderCustomHeadlessCE}"
#         p:after="r[@uid='{4D8B0653-6834-4CF4-A6EA-14C64F16BB82}']"
#         s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}"
#         s:par="Id=ExpanderCustomHeadlessCE"
#         s:ph="" />
#     <r uid="{ID of DraggableCustomHeadlessCE}"
#         p:after="r[@uid='{ID of ExpanderCustomHeadlessCE}']"
#         s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}"
#         s:par="Id=DraggableCustomHeadlessCE"
#         s:ph="ExpanderCustomHeadlessCE.Body" />
# 20) Copy all items under /sitecore/Forms into HEADLESS_TENANT/Datasources, excluding the Project folder. Preserve the full structure, children, templates, and fields, excluding Sortorder and unnecessary metadata. When items use custom Form templates, replace references to /sitecore/templates/System/Forms/* with the corresponding templates under /sitecore/Forms/Project/HEADLESS_TENANT/Templates/*.

# STEPS 17-20: add "DraggableCustomHeadlessCE" (StaticData) and "ExpanderCustomHeadlessCE" (HeaderText) to the Renderings in "/sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design":
#   <r uid="{HERE THE ID OF ExpanderCustomHeadlessCE}" p:after="r[@uid='{4D8B0653-6834-4CF4-A6EA-14C64F16BB82}']" s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}" s:par="Id=ExpanderCustomHeadlessCE" s:ph="" /><r uid="{THERE THE ID OF DraggableCustomHeadlessCE}" p:after="r[@uid='HERE THE ID OF ExpanderCustomHeadlessCE']" s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}" s:par="Id=DraggableCustomHeadlessCE" s:ph="ExpanderCustomHeadlessCE.Body" />
# (You can't use Presentation | Details)
# current layout:
# <r xmlns:p="p" xmlns:s="s" p:p="1">
#     <d id="{FE5D7FDF-89C0-4D99-9AA3-B5FBD009C9F3}">
#         <r uid="{A03CA645-AD3E-40AF-9694-D98B4057AAD3}" p:before="*" s:id="{08994B8F-7BF1-4963-815D-0FA8D75B3D86}" s:par="Id=SpacingBorder2&amp;PaddingType=Top&amp;UsePadding=1" s:ph="" />
#         <r uid="{512C2CE2-73E5-440F-9D90-92AB67223CE2}" p:after="r[@uid='{A03CA645-AD3E-40AF-9694-D98B4057AAD3}']" s:id="{EFCD0AB0-5B9D-4F1D-AB81-BE0336CD273C}" s:par="Id=ComponentsTitle" s:ph="" />
#         <r uid="{64BA0C1C-B4F1-4012-96AA-4D0E199AF5E2}" p:after="r[@uid='{512C2CE2-73E5-440F-9D90-92AB67223CE2}']" s:id="{08994B8F-7BF1-4963-815D-0FA8D75B3D86}" s:par="Id=SpacingBorder1" s:ph="" />
#         <r uid="{6B1B70A9-6236-4447-B4B3-5F6082A61B8B}" p:after="r[@uid='{64BA0C1C-B4F1-4012-96AA-4D0E199AF5E2}']" s:id="{EFCD0AB0-5B9D-4F1D-AB81-BE0336CD273C}" s:par="Id=ComponentsDescription" s:ph="" />
#         <r uid="{ED3AE365-02C5-4B10-8ECF-E2283DEC668B}" p:after="r[@uid='{6B1B70A9-6236-4447-B4B3-5F6082A61B8B}']" s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}" s:par="Id=ExpanderBasic" s:ph="" />
#         <r uid="{73C608EF-04ED-4AE3-B7D5-025C75EE1A87}" p:after="r[@uid='{ED3AE365-02C5-4B10-8ECF-E2283DEC668B}']" s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}" s:par="Id=ExpanderCustomCE" s:ph="" />
#         <r uid="{F4D6816C-A056-4F13-8799-D4C697C89EA5}" p:after="r[@uid='{73C608EF-04ED-4AE3-B7D5-025C75EE1A87}']" s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}" s:par="Id=ExpanderLists" s:ph="" />
#         <r uid="{25799735-35AF-48E6-8E2F-0D35438C2C15}" p:after="r[@uid='{F4D6816C-A056-4F13-8799-D4C697C89EA5}']" s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}" s:par="Id=ExpanderSecurity" s:ph="" />
#         <r uid="{F4B0C881-F46E-47BB-B76B-C3219BF16D4A}" p:after="r[@uid='{25799735-35AF-48E6-8E2F-0D35438C2C15}']" s:id="{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}" s:par="Id=ExpanderStructure&amp;VisualStyle=ContextPane" s:ph="" />
#         <r uid="{85DEAD48-AC75-4B74-AAFB-079D379E0C1B}" p:after="r[@uid='{F4B0C881-F46E-47BB-B76B-C3219BF16D4A}']" s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}" s:par="Id=DraggableBasic" s:ph="ExpanderBasic.Body" />
#         <r uid="{4839BDFB-0BD1-40C2-99C2-4E207C71F8C5}" p:after="r[@uid='{85DEAD48-AC75-4B74-AAFB-079D379E0C1B}']" s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}" s:par="Id=DraggableCustomCE" s:ph="ExpanderCustomCE.Body" />
#         <r uid="{993477DF-EC32-476E-B71E-E9D75F51A8A2}" p:after="r[@uid='{4839BDFB-0BD1-40C2-99C2-4E207C71F8C5}']" s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}" s:par="Id=DraggableLists" s:ph="ExpanderLists.Body" />
#         <r uid="{4D8B0653-6834-4CF4-A6EA-14C64F16BB82}" p:after="r[@uid='{993477DF-EC32-476E-B71E-E9D75F51A8A2}']" s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}" s:par="Id=DraggableSecurity" s:ph="ExpanderSecurity.Body" />
#         <r uid="{D7435984-DD5D-41A4-B98F-20FCD08AADCE}" p:after="*[1=2]" s:id="{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}" s:par="Id=DraggableStructure" s:ph="ExpanderStructure.Body" />
#     </d>
# </r>

#################################################################################################################################

$formsRoot = "master:/sitecore/Forms"
$projectRoot = "$formsRoot/Project"
$tenant = "$projectRoot/HEADLESS_TENANT"
$icon = "applications/32x32/folder_window.png"

function Ensure-Folder($path, $name, $iconPath = $null) {
    if (-not (Test-Path "$path/$name")) {
        $item = New-Item -Path $path -Name $name -ItemType "Common/Folder"
        if ($iconPath) {
            $item.Editing.BeginEdit() | Out-Null
            $item["__Icon"] = $iconPath
            $item.Editing.EndEdit() | Out-Null
        }
        $item
    } else {
        Get-Item "$path/$name"
    }
}

function Copy-ItemClean($source, $dest) {
    Copy-Item -Path $source -Destination $dest -Recurse -Force
}

function Remove-SortOrderRecursively($item) {
    $item["__Sortorder"] = ""
    foreach ($child in $item.GetChildren()) {
        Remove-SortOrderRecursively $child
    }
}

# ---------------- STEPS 1–6 ----------------
Ensure-Folder $formsRoot "Project" $icon | Out-Null
Ensure-Folder $projectRoot "HEADLESS_TENANT" | Out-Null
Ensure-Folder $tenant "Datasources" | Out-Null
Ensure-Folder $tenant "Settings" | Out-Null
Ensure-Folder $tenant "Templates" | Out-Null
Ensure-Folder "$tenant/Templates" "Settings" | Out-Null

# ---------------- STEP 7 -------------------
$sourcePath = "master:/sitecore/templates/System/Forms/BP Prefilled Data Item"
$destinationPath = "$tenant/Templates/Settings/BP Prefilled Data Item"
Copy-Item -Path $sourcePath -Destination "$tenant/Templates/Settings"
$copied = Get-Item -Path $destinationPath
$copied.Editing.BeginEdit() | Out-Null
$copied.Name = "CE - BP Prefilled Data"
$copied.Editing.EndEdit() | Out-Null


# ---------------- STEPS 8–9 ----------------
Ensure-Folder "$tenant/Templates" "Fields" | Out-Null
$fieldsToCopy = @("CE Checkbox", "CE Dropdown", "CE RadioButton", "CE Four Column Table", "CE Input")
foreach ($f in $fieldsToCopy) {
    Copy-ItemClean "master:/sitecore/templates/System/Forms/Fields/$f" "$tenant/Templates/Fields"
}

# ---------------- STEPS 10–12 ----------------
Ensure-Folder "$tenant/Settings" "Field Types" | Out-Null
Get-ChildItem "master:/sitecore/system/Settings/Forms/Field Types/CE TFWK" | ForEach-Object {
    Copy-ItemClean $_.Paths.FullPath "$tenant/Settings/Field Types"
}
Copy-ItemClean "master:/sitecore/system/Settings/Forms/Field Types/Basic/CE - Fields Styling" "$tenant/Settings/Field Types"

# ---------------- STEPS 13–14 ----------------
Ensure-Folder "$tenant/Settings" "E-mail Templates" | Out-Null
Get-ChildItem "master:/sitecore/system/Settings/Forms/E-mail Templates" | ForEach-Object {
    Copy-ItemClean $_.Paths.FullPath "$tenant/Settings/E-mail Templates"
}

# ---------------- STEPS 15–16 ----------------
Ensure-Folder "$tenant/Settings" "Submit Actions" | Out-Null
$submitActions = @(
    "Street Light Outage Report Submit",
    "Street Light Outage Search Submit",
    "Send Confirmation E-mail",
    "Send E-mail"
)
foreach ($sa in $submitActions) {
    Copy-ItemClean "master:/sitecore/system/Settings/Forms/Submit Actions/$sa" "$tenant/Settings/Submit Actions"
}

# ---------------- STEPS 17–18 (CORE) ----------------
$coreBase = "core:/sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design/PageSettings"
#
$copy = Copy-Item -Path "$coreBase/ExpanderCustomCE" -Destination $coreBase -PassThru
Rename-Item $copy -NewName "ExpanderCustomHeadlessCE"
$expander = Get-Item "$coreBase/ExpanderCustomHeadlessCE"
$expander.Editing.BeginEdit() | Out-Null
$expander["HeaderText"] = "CE - Custom Headless Fields"
$expander["__Sortorder"] = ""
$expander.Editing.EndEdit() | Out-Null
#
$copy = Copy-Item -Path "$coreBase/DraggableCustomCE" -Destination $coreBase -PassThru
Rename-Item $copy -NewName "DraggableCustomHeadlessCE"
$draggable = Get-Item "$coreBase/DraggableCustomHeadlessCE"
$fieldTypesFolder = Get-Item "$tenant/Settings/Field Types/CE TFWK"
$draggable.Editing.BeginEdit() | Out-Null
$draggable["StaticData"] = $fieldTypesFolder.ID.ToString()
$draggable["__Sortorder"] = ""
$draggable.Editing.EndEdit() | Out-Null

# ---------------- STEP 19 ----------------
$designItem = Get-Item "core:/sitecore/client/Applications/FormsBuilder/Pages/FormDesigner/PageSettings/InfoTabControl/Design"
$expanderId = $expander.ID
$draggableId = $draggable.ID
$layout = $designItem["__Renderings"]
$layout += "<r uid='{$($expanderId)}' p:after=""r[@uid='{4D8B0653-6834-4CF4-A6EA-14C64F16BB82}']"" s:id='{1CA7EB02-74E0-42F9-B8C9-32E62FD505BD}' s:par='Id=ExpanderCustomHeadlessCE' s:ph='' />"
$layout += "<r uid='{$($draggableId)}' p:after=""r[@uid='{$($expanderId)}']"" s:id='{E3DDC819-50A5-477A-A3A3-4CDCF3C7B5A4}' s:par='Id=DraggableCustomHeadlessCE' s:ph='ExpanderCustomHeadlessCE.Body' />"
$designItem["__Renderings"] = $layout

# ---------------- STEP 20 ----------------
Get-ChildItem $formsRoot | Where-Object { $_.Name -ne "Project" } | ForEach-Object {
    Copy-ItemClean $_.Paths.FullPath "$tenant/Datasources"
}

Write-Host "FINISHED"
