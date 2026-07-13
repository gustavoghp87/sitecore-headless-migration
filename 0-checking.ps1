# TODO: add "/sitecore/system/Settings/Project/HEADLESS_TENANT/Validation Rules/Field Rules/" to Unicorn and SCS
# TODO: add "/sitecore/system/Settings/Services/Rendering Hosts/HeadlessSite Rendering Host" to Unicorn and SCS
# TODO: add "/sitecore/system/Workflows/CE Workflow" to Unicorn and SCS
# TODO: we need some checkboxes to replace the three MVC layouts

#################################################################################################################################

# Before running the program:
# 1) remove "SlideCarouselSection" from "/sitecore/templates/CE/Folders/..." "Slide CarouselI Folder", "Slideshow Slides Folder" and "Slideshow Folder" (SV -> Insert Options)
# 2) delete "/sitecore/templates/CE/Pages/Components/SlideCarouselSection" template (and children: SV)
# 3) optional: delete "/sitecore/system/Settings/Validation Rules/Item Rules/CE/Min Slides 3" and "/sitecore/system/Settings/Validation Rules/Item Rules/CE/Max Slides 5" 
# 4) remove "BreakingNewsRendering - Deprecated" from:
#   "/sitecore/content/Home/residential/account-and-billing/start-stop-service"
#   "/sitecore/content/Home/residential" (Layouts)
#   "/sitecore/content/Home/residential/account-and-billing/rates/electric-rates-and-programs/electric-charges-explained" ("BreakingNewsRendering - Deprecated")
#   "/sitecore/content/Home/residential/account-and-billing/start-stop-service" ("BreakingNewsRendering - Deprecated")
# or just the deleted datasource "{A0B896F6-A117-40F3-AC9A-92B16D4DD7EA}"
# 5) delete "/sitecore/layout/Placeholder Settings/Post Page", "{9AB8376F-1EA4-41BB-A866-CBB5E8615B2E}" (not being used and having a broken link)
# 6) "scphWarnings" in Web is obsolete
# 7) fix duplicated folders:
#     DUPLICATE PATH: /sitecore/content/Configuration/Accordions/business/products-and-services
#     DUPLICATE PATH: /sitecore/content/Configuration/Accordions/company/careers
#     DUPLICATE PATH: /sitecore/content/Configuration/Accordions/residential/programs-and-services/payment-assistance
#     DUPLICATE PATH: /sitecore/content/Configuration/Accordions/residential/programs-and-services/powermifleet
#     DUPLICATE PATH: /sitecore/content/Configuration/Call To Actions/billing-and-payment/about-your-bill
#     DUPLICATE PATH: /sitecore/content/Configuration/Call To Actions/business/programs-and-services
#     DUPLICATE PATH: /sitecore/content/Configuration/Call To Actions/prepay-page
#     DUPLICATE PATH: /sitecore/content/Configuration/Call To Actions/programs-services/payment-assistance
#     DUPLICATE PATH: /sitecore/content/Configuration/Call To Actions/residential/rates/nighttime-savers
#     DUPLICATE PATH: /sitecore/content/Configuration/Call To Actions/residential/save-money-energy
#     DUPLICATE PATH: /sitecore/content/Configuration/Content Blocks/business/products-and-services/demand-response
#     DUPLICATE PATH: /sitecore/content/Configuration/Content Blocks/company/careers
#     DUPLICATE PATH: /sitecore/content/Configuration/Content Blocks/company/electric-generation
#     DUPLICATE PATH: /sitecore/content/Configuration/Content Blocks/residential/programs-and-services/payment-assistance
#     DUPLICATE PATH: /sitecore/content/Configuration/Content Blocks/residential/programs-and-services/service-connection
#     DUPLICATE PATH: /sitecore/content/Configuration/Content Blocks/residential/save-money-energy
#     DUPLICATE PATH: /sitecore/content/Configuration/Descriptors/business/products-and-services
#     DUPLICATE PATH: /sitecore/content/Configuration/Descriptors/Clean Energy Plan
#     DUPLICATE PATH: /sitecore/content/Configuration/Feature Block/rates/nighttime-savers
#     DUPLICATE PATH: /sitecore/content/Configuration/Filtering/FilterQuestions/Compare Programs
#     DUPLICATE PATH: /sitecore/content/Configuration/Filtering/FilterQuestions/Residential Rebates
#     DUPLICATE PATH: /sitecore/content/Configuration/Footer/SocialMediaTypes
#     DUPLICATE PATH: /sitecore/content/Configuration/Header/MobileContact
#     DUPLICATE PATH: /sitecore/content/Configuration/Paragraph Block/Business/products-and-services
#     DUPLICATE PATH: /sitecore/content/Configuration/Photo Add Blocks/residential/save-money-energy
#     DUPLICATE PATH: /sitecore/content/Configuration/Section Headers 2/business/programs-and-services
#     DUPLICATE PATH: /sitecore/content/Configuration/Section Headers 2/company/career
#     DUPLICATE PATH: /sitecore/content/Configuration/Section Headers 2/residential/programs-and-services/service-connection
#     DUPLICATE PATH: /sitecore/content/Configuration/Tips Block/business/products-and-services

# use this to fix them:

# CONFIG
$rootPath = "master:/sitecore/content/Configuration"
$nodeTemplateId = "{239F9CF4-E5A0-44E0-B342-0F32CD4C6D8B}"
$ceTemplateRoot = "/sitecore/templates/CE"
$allItems = Get-ChildItem -Path $rootPath -Recurse
$duplicates = $allItems | Group-Object { $_.Paths.FullPath } | Where-Object { $_.Count -gt 1 }
$pairs = @()
# -------- DETECTION PHASE --------
foreach ($group in $duplicates) {
    $items = $group.Group
    $keep = $null
    $remove = $null
    # Rule 1: Node template is always removed
    $nodeItem = $items | Where-Object { $_.TemplateID.ToString().ToUpper() -eq $nodeTemplateId }
    if ($nodeItem -and $nodeItem.Count -eq 1) {
        $remove = $nodeItem
        $keep = $items | Where-Object { $_.ID -ne $remove.ID }
    }
    # Rule 2: Insert Options
    if (-not $keep) {
        $withInsert = $items | Where-Object { $_.Template.InsertOptions.Count -gt 0 }
        if ($withInsert.Count -eq 1) {
            $keep = $withInsert
            $remove = $items | Where-Object { $_.ID -ne $keep.ID }
        }
    }
    # Rule 3: Template under /CE
    if (-not $keep) {
        $ceBased = $items | Where-Object {
            $_.Template.InnerItem.Paths.FullPath -like "$ceTemplateRoot/*"
        }
        if ($ceBased.Count -eq 1) {
            $keep = $ceBased
            $remove = $items | Where-Object { $_.ID -ne $keep.ID }
        }
    }
    # Rule 4: Custom icon
    if (-not $keep) {
        $customIcon = $items | Where-Object { $_.Appearance.Icon -and $_.Appearance.Icon -notlike "*folder*" }
        if ($customIcon.Count -eq 1) {
            $keep = $customIcon
            $remove = $items | Where-Object { $_.ID -ne $keep.ID }
        }
    }
    # Fallback: keep first
    if (-not $keep) {
        $keep = $items[0]
        $remove = $items[1]
    }
    $pairs += [PSCustomObject]@{
        Keep   = $keep
        Remove = $remove
    }
}
# -------- MUTATION PHASE --------
foreach ($pair in $pairs) {
    $keepItem   = $pair.Keep
    $removeItem = $pair.Remove
    Write-Host "DUPLICATE FOUND: $($keepItem.Paths.FullPath)"
    Write-Host "    Moving children from: $($removeItem.ID)"
    foreach ($child in $removeItem.GetChildren()) {
        $child.MoveTo($keepItem)
    }
    if ($removeItem.GetChildren().Count -eq 0) {
        $removeItem.Delete()
        Write-Host "    Deleted: $($removeItem.ID)"
    }
}

#################################################################################################################################


#################################################################################################################################
##
##  This script:
##    -lists the personalization rules per page per rendering
##
#################################################################################################################################

# $authUserID = "{C924A5D5-C169-477C-9B85-62D1B4EB7640}";
# $customRuleZipCodeID = "{EC270330-5BC6-4198-ACA1-0B7012070357}";
# $customRuleScheduledOutageID = "{CD21DA95-9F25-49BA-B7B7-F395A2FE9A76}";
# $customRuleQueryStringID = "{FE2336CF-45D4-49C1-9037-2B00478E2E3F}";

Get-ChildItem -Path "master:/sitecore/content/Home" -Recurse | ForEach-Object {
    $item = $_
    $renderings = Get-Rendering -Item $item -FinalLayout
    foreach ($r in $renderings) {
        if (-not $r.Rules -or $r.Rules.Count -eq 0) {
            continue
        }
        foreach ($ruleSet in $r.Rules) {
            [xml]$xml = $ruleSet
            foreach ($rule in $xml.ruleset.rule) {
                [PSCustomObject]@{
                    Page        = $item.Paths.FullPath.Replace("/sitecore/content/", "")
                    Rendering   = $r.ItemID.ToString()
                    ConditionIds = ($rule.conditions.condition | ForEach-Object { $_.id }) -join ", "
                    ActionIds    = ($rule.actions.action | ForEach-Object { $_.id }) -join ", "
                }
            }
        }
    }
}

Get-ChildItem -Path "master:/sitecore/content/Home" -Recurse | ForEach-Object {
    $item = $_
    $renderings = Get-Rendering -Item $item -FinalLayout
    foreach ($r in $renderings) {
        if (-not $r.Rules -or $r.Rules.Count -eq 0) {
            continue
        }
        foreach ($ruleSet in $r.Rules) {
            [xml]$xml = $ruleSet
            foreach ($rule in $xml.ruleset.rule) {
                $dsPath = $null
                if ([Sitecore.Data.ID]::IsID($r.Datasource)) {
                    $dsItem = Get-Item "master:$($r.Datasource)" -ErrorAction SilentlyContinue
                    if ($dsItem) {
                        $dsPath = $dsItem.Paths.FullPath
                    }
                }
                if ($null -eq $dsPath) {
                    $dsPath = $r.Datasource  # broken reference... to remove
                }
                [PSCustomObject]@{
                    Page       = $item.Paths.FullPath.Replace("/sitecore/content/Home", "")
                    DataSource = $dsPath
                }
            }
        }
    }
}


#################################################################################################################################
##
##  This script:
##    -checks old references
##
#################################################################################################################################

$mvcForms = "/sitecore/Forms/*"
$headlessForms = "/sitecore/Forms/Project/HEADLESS_TENANT/*"
$pathsToCheck = @(
    "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Home",
    "master:/sitecore/content/HEADLESS_TENANT/HeadlessSite/Data",
    "master:/sitecore/templates/Project/HEADLESS_TENANT"
)

function Find-CEReferences {
    param ([Sitecore.Data.Items.Item]$item)
    foreach ($field in $item.Fields) {
        $targetItem = $null
        try {
            $targetItem = $field.GetItem()
        } catch {}
        if ($null -ne $targetItem) {
            $path = $targetItem.Paths.FullPath
            if ($path -match "/CE/") {
                Write-Host "CE REF: $($item.Paths.FullPath)  --->  Field: $($field.Name)  --->  Target: $path"
            }
            if ($path -like $mvcForms -and $path -notlike $headlessForms) {
                Write-Host "FOREIGN FORM REF: $($item.Paths.FullPath)  --->  Field: $($field.Name)  --->  Target: $path"
            }
        }
    }
    foreach ($child in $item.Children) {
        Find-CEReferences -item $child
    }
}

foreach ($path in $pathsToCheck) {
    $rootItem = Get-Item $path
    if ($null -ne $rootItem) {
        Find-CEReferences -item $rootItem
    }
}
