-- UI/Crafting.lua: the professions window's crafting page on Forever (surface "crafting", area "ui",
-- ADR-016, ADR-029): the recipe list and the recipe form of ProfessionsFrame.CraftingPage.
-- Entry points on camelot: TRADE_SKILL_SHOW → GameEvent.HandleTradeSkillShow → ShowProfessionsFrame()
-- (blizzard_game/mainline/eventrouting.lua:107, eventimplementation.lua:475–477), a profession side tab
-- (ProfessionsFrameRightTabMixin:OnClick, blizzard_professionstemplates/blizzard_professionstemplates.lua:982–989)
-- and an item's OpenProfessionUIToSkillLine (blizzard_professions_bootstrap.lua:13–22). camelot's ProfessionsFrame
-- has two pages only, CraftingPage and BookPage (camelot/blizzard_professionsframe.xml:66–79): the specializations
-- and crafter-orders pages are never built. Blizzard_Professions is load-on-demand (WFJ.LoadOnDemand.when).
-- Every widget is parentKey-only (dotted Compat names). Writers, each a method looked up on the instance:
--   CraftingPage:ValidateControls (blizzard_professionscrafting.lua:719–840; called :122, 128, 309, 345, 470, 995)
--     → CreateButton  SetTextToFit(CREATE_PROFESSION | CREATE_PROFESSION_ENCHANT | PROFESSIONS_CRAFTING_RECRAFT, or
--                     the recipe's abilityVerb / alternateVerb: client data, left English by `only`) (:764–785);
--     → CreateAllButton  PROFESSIONS_CREATE_ALL_FORMAT "%s [%d]" around PROFESSIONS_CREATE_ALL /
--                     PROFESSIONS_ENCHANT_ALL (or abilityAllVerb, client data) (:767, 787–794);
--   SchematicForm:Init (blizzard_professionsrecipeschematicform.lua:353; called from the page :466, 990) →
--     RecipeSourceButton.Text  TRADESKILL_NEXT_RANK_HEADER | TRADESKILL_UNLEARNED_RECIPE_HEADER (:641–645),
--     OptionalReagents.Label   PROFESSIONS_REAGENT_CONTAINER_ENCHANT_LABEL | PROFESSIONS_OPTIONAL_REAGENT_
--                              CONTAINER_LABEL (:1261–1264),
--     Cooldown                 COOLDOWN_EXPIRES_AT_MIDNIGHT | TRADESKILL_CHARGES_REMAINING (:566, 585); the other
--                              forms join a formatted duration and stay English.
-- Static (XML text / KeyValue, written at load): ViewGuildCraftersButton (blizzard_professionscrafting.xml:220),
--   the guild crafters list's title (GuildFrame.Title ← GUILD_CRAFTERS, blizzard_professionsguildmemberlist.lua:21),
--   RecipeList.NoResultsText and the search box's placeholder (blizzard_professionsrecipelist.xml:13, 53),
--   Reagents / FinishingReagents labels (labelText, ProfessionsReagentContainerMixin:OnLoad,
--   blizzard_professionstemplates.lua:186–192; schematicform.xml:66–88), FirstCraftBonus.Text (xml:177), and the
--   crafting results panel's title: ScrollingFlatPanelMixin:OnLoad → SetTitle(panelTitle =
--   PROFESSIONS_CRAFT_OUTPUT_TITLE) (blizzard_uipanels_game/mainline/scrollingflatpanel.lua:6;
--   blizzard_professionscraftingoutputlog.xml:136), through Labels.title.
-- The recipe list's rows (a ScrollBox tree of pooled frames, blizzard_professionsrecipelist.lua:21–86), followed with
--   ScrollUtil.AddInitializedFrameCallback and keyed by the row widget: a category row's header (ButtonText, written
--   by ProfessionsRecipeListCategoryMixin:Init → SetHeaderText(categoryInfo.name), :207; listtemplates.lua:21, 57)
--   is C_TradeSkillUI.GetCategoryInfo's name, a TradeSkillCategory row (TradeSkillCategory.Name_lang, ADR-042), or
--   the favourites category, PROFESSIONS_CATEGORY_FAVORITE (blizzard_professions.lua:844): those are the keys it may
--   show. A profession's own name has no row there and stays English. The unlearned divider's Label is XML text
--   PROFESSIONS_CATEGORY_UNLEARNED (recipelist.xml:98); a recipe row's Label is the recipe's name (forbidden), and
--   its SkillUps icon owns a tooltip of one line, PROFESSIONS_SKILL_UP_EASY / _MEDIUM / _OPTIMAL
--   (recipelist.lua:282–316), registered per row.
-- The enchant target slot (form.enchantSlot, built for an Enchant-type recipe by the form's Init,
--   schematicform.lua:1177–1188): its Name is SetNameText(PROFESSIONS_ADD_ENCHANT) at Init and ClearReagent
--   (enchantslot.lua:8, 65), shown after the form's Init and after each SetNameText (hooked on the instance); an
--   allocated item's name replaces it (SetItem, :72) and the stale record is dropped. Its button's tooltip is
--   ENCHANT_TARGET_TOOLTIP_CLICK_TO_ADD (:1240) when empty, the item's own tooltip once filled.
-- The item picker flyout (one unnamed frame, blizzard_professionsrecipeflyoutinstance.lua:1): OpenProfessionsItemFlyout
--   (anchorTo, owner, behavior) re-parents it to the form (:12–22); it opens from the enchant slot (schematicform.lua:
--   1201) and the optional-reagent slots. Its OnLoad wrote Text = PROFESSIONS_PICKER_NO_AVAILABLE_REAGENTS (shown
--   when nothing qualifies) and HideUnownedCheckbox.text = PROFESSIONS_HIDE_UNOWNED_REAGENTS (recipeflyout.lua:
--   165–167). The global is post-hooked; the flyout is found among the owner's children by those two fields.
-- Help tooltips: LinkButton → GameTooltip:SetText(LINK_TRADESKILL_TOOLTIP) (blizzard_professionscrafting.lua:18–21);
--   FirstCraftBonus → PROFESSIONS_FIRST_CRAFT_DESCRIPTION (schematicform.lua:171–175); FavoriteButton →
--   BATTLE_PET_FAVORITE | BATTLE_PET_UNFAVORITE (SetFavoriteTooltip, :152–156, on enter and on click), each on the
--   window's form and on the chat link's (InspectRecipeFrame, the same template); the form itself owns the
--   required-tool / crafting-station hyperlink tooltip, PROFESSIONS_REQUIREMENT_TOOL | _TABLE (:1536–1544). Each
--   owner is restricted to its keys.
-- Composites (ADR-038):
--   the create buttons' disabled reason: SetCreateButtonTooltipText writes RED(PROFESSIONS_RECIPE_COOLDOWN |
--     PROFESSIONS_INSUFFICIENT_REAGENTS | PROFESSIONS_MISSING_REQUIREMENT) into CreateButton / CreateAllButton
--     .tooltipText (blizzard_professionscrafting.lua:638–653, 811–813), shown by the button's OnEnter (the template is
--     not in the extract: an in-game check); both buttons are owners restricted to those keys (`wrapped`);
--   the required tools line: form.UpdateRequiredTools, set per recipe by Init and run by form:Update
--     (schematicform.lua:258–266, 735–752): RequiredTools / RecraftingRequiredTools = PROFESSIONS_REQUIRED_TOOLS with
--     the tool list kept as written (`text`), shown after Update and Init;
--   TrackRecipeCheckbox.Text = LIGHTGRAY(PROFESSIONS_TRACK_RECIPE) (schematicform.lua:125, `wrapped`);
--   the enchant slot's filled tooltip: SetItemByGUID, then ENCHANT_TARGET_TOOLTIP_CLICK_TO_REPLACE appended
--     (schematicform.lua:1225–1243); an item tooltip, so after GameTooltip:Show with the slot's button as owner the
--     appended line is shown by HelpTooltip.appended (itemAppended), the item's lines left to UI/Tooltip;
--   the output log: an enchant result's ItemContainer.Text = ENCHANTED_TOOLTIP_LINE with the item's name kept, written
--     when the item loads (craftingoutputlog.lua:29–40); each pooled element's Text is followed (SetText post-hook).
-- Names (area namespell / nameitem, UI/NameText: Blizzard's official names, or the project's own for what Forever
--   added, pipeline/nomi_coniati.tsv; never dictionary words): the list's recipe names
--   (blizzard_professionsrecipelist.lua:247), the form's output name and its required reagents, the rank bar's
--   profession name ("Cooking 1/75"), and each required tool (PROFESSIONS_REQUIRED_TOOLS' `nameList` argument).
-- The recipe's description: the recipe spell's own (spell.description, area "spells"), shown after
--   UpdateRecipeDescription. The recipe list's FilterDropdown: FILTER (WowStyle1FilterDropdownTemplate,
--   blizzard_menu/classic/menutemplates.xml:73–76), through Labels.dropdown.
-- Never touched by the dictionary: the EditBoxes (both search boxes, the create-count box), the recipe's sub text and
--   description (OutputSubText, Description), any category name with no TradeSkillCategory row. The window title is
--   UI/Professions' (the same frame; a profession's name here).
local _, WFJ = ...
local Crafting = {}
WFJ.Crafting = Crafting

local SURFACE = "crafting"
Crafting.SURFACE = SURFACE
local Compat = WFJ.Compat

local ADDON = "Blizzard_Professions"
local PAGE = "ProfessionsFrame.CraftingPage"
local FORM = PAGE .. ".SchematicForm"
local INSPECT = "InspectRecipeFrame.SchematicForm" -- the recipe a chat link opens: the same form template

Crafting.NEVER_TOUCH = { PAGE .. ".RecipeList.SearchBox", PAGE .. ".MinimizedSearchBox",
  PAGE .. ".CreateMultipleInputBox", FORM .. ".OutputText", FORM .. ".OutputSubText", FORM .. ".Description",
  FORM .. ".RecraftingOutputText" }

local CANDIDATES = {
  page = { PAGE }, form = { FORM }, outputLog = { PAGE .. ".CraftingOutputLog" },
  linkButton = { PAGE .. ".LinkButton" },
  createButton = { PAGE .. ".CreateButton" }, createAllButton = { PAGE .. ".CreateAllButton" },
  guildCrafters = { PAGE .. ".ViewGuildCraftersButton" }, guildTitle = { PAGE .. ".GuildFrame.Title" },
  noResults = { PAGE .. ".RecipeList.NoResultsText" },
  searchHint = { PAGE .. ".RecipeList.SearchBox.Instructions" },
  reagents = { FORM .. ".Reagents.Label" }, optionalReagents = { FORM .. ".OptionalReagents.Label" },
  finishingReagents = { FORM .. ".FinishingReagents.Label" }, firstCraft = { FORM .. ".FirstCraftBonus.Text" },
  recipeSource = { FORM .. ".RecipeSourceButton.Text" }, cooldown = { FORM .. ".Cooldown" },
  firstCraftBonus = { FORM .. ".FirstCraftBonus" }, favorite = { FORM .. ".FavoriteButton" },
  inspectBonus = { INSPECT .. ".FirstCraftBonus" }, inspectFavorite = { INSPECT .. ".FavoriteButton" },
  listBox = { PAGE .. ".RecipeList.ScrollBox" }, scrollUtil = { "ScrollUtil" },
  openFlyout = { "OpenProfessionsItemFlyout" },
  requiredTools = { FORM .. ".RequiredTools" }, recraftTools = { FORM .. ".RecraftingRequiredTools" },
  trackRecipe = { FORM .. ".TrackRecipeCheckbox.Text" }, outputBox = { PAGE .. ".CraftingOutputLog.ScrollBox" },
  tooltip = { "GameTooltip" },
  rankBar = { PAGE .. ".RankBar" }, rankText = { PAGE .. ".RankBar.Rank.Text" },
  filter = { PAGE .. ".RecipeList.FilterDropdown" },
}

local function only(...) return { only = { ... } } end
-- a category header: Favorites, or the category's TradeSkillCategory row (Labels caches the set per index)
local function category() return WFJ.Labels.familiesWith({ "PROFESSIONS_CATEGORY_FAVORITE" }, "TradeSkillCategory") end
local CREATE = only("CREATE_PROFESSION", "CREATE_PROFESSION_ENCHANT", "PROFESSIONS_CRAFTING_RECRAFT")
local CREATE_ALL = only("PROFESSIONS_CREATE_ALL_FORMAT")
local OUTPUT_TITLE = only("PROFESSIONS_CRAFT_OUTPUT_TITLE")
local LINK = only("LINK_TRADESKILL_TOOLTIP")
local UNLEARNED = only("PROFESSIONS_CATEGORY_UNLEARNED")
local SKILL_UP = only("PROFESSIONS_SKILL_UP_EASY", "PROFESSIONS_SKILL_UP_MEDIUM", "PROFESSIONS_SKILL_UP_OPTIMAL")
local ENCHANT_SLOT = only("PROFESSIONS_ADD_ENCHANT")
local ENCHANT_TIP = only("ENCHANT_TARGET_TOOLTIP_CLICK_TO_ADD")
local FIRST_CRAFT_TIP = only("PROFESSIONS_FIRST_CRAFT_DESCRIPTION")
local FAVORITE_TIP = only("BATTLE_PET_FAVORITE", "BATTLE_PET_UNFAVORITE")
local REQUIREMENT_TIP = only("PROFESSIONS_REQUIREMENT_TOOL", "PROFESSIONS_REQUIREMENT_TABLE")
local FLYOUT_EMPTY = only("PROFESSIONS_PICKER_NO_AVAILABLE_REAGENTS")
local FLYOUT_HIDE = only("PROFESSIONS_HIDE_UNOWNED_REAGENTS")
local CREATE_TIP = only("PROFESSIONS_RECIPE_COOLDOWN", "PROFESSIONS_INSUFFICIENT_REAGENTS",
  "PROFESSIONS_MISSING_REQUIREMENT")
local TOOLS = only("PROFESSIONS_REQUIRED_TOOLS")
local FILTER = only("FILTER")
local REPLACE_TIP = only("ENCHANT_TARGET_TOOLTIP_CLICK_TO_REPLACE")
local ENCHANTED = only("ENCHANTED_TOOLTIP_LINE")
local STATIC = {
  { "guildCrafters", only("GUILD_TRADE_SKILL_VIEW_CRAFTERS") }, { "guildTitle", only("GUILD_CRAFTERS") },
  { "noResults", only("PROFESSIONS_NO_JOURNAL_ENTRIES") }, { "searchHint", only("SEARCH") },
  { "reagents", only("PROFESSIONS_REAGENT_CONTAINER_LABEL") },
  { "finishingReagents", only("PROFESSIONS_CRAFTING_FINISHING_HEADER") },
  { "firstCraft", only("PROFESSIONS_FIRST_CRAFT") },
}
local FORM_WRITTEN = {
  { "recipeSource", only("TRADESKILL_NEXT_RANK_HEADER", "TRADESKILL_UNLEARNED_RECIPE_HEADER",
    "PROFESSIONS_RECIPE_UNLEARNED") },
  { "optionalReagents", only("PROFESSIONS_OPTIONAL_REAGENT_CONTAINER_LABEL",
    "PROFESSIONS_REAGENT_CONTAINER_ENCHANT_LABEL") },
  { "cooldown", only("COOLDOWN_EXPIRES_AT_MIDNIGHT", "TRADESKILL_CHARGES_REMAINING") },
  { "requiredTools", TOOLS }, { "recraftTools", TOOLS }, { "trackRecipe", only("PROFESSIONS_TRACK_RECIPE") },
}

-- a recipe's name: the spell's, or the item it makes
local RECIPE = { "namespell", "nameitem" }

local function get(key) return Compat.get(SURFACE, key) end
local function declare()
  for key, names in pairs(CANDIDATES) do Compat.declare(SURFACE, key, names) end
end

local function showList(list)
  local items = {}
  for i, entry in ipairs(list) do items[i] = { entry[1], get(entry[1]), entry[2] } end
  return WFJ.Labels.showAll(SURFACE, items)
end

-- hooksecurefunc target (CraftingPage:ValidateControls). → the number of dictionary words found.
function Crafting.onControls()
  return WFJ.Labels.showAll(SURFACE, { { "createButton", get("createButton"), CREATE },
    { "createAllButton", get("createAllButton"), CREATE_ALL } })
end

-- The enchant target slot's placeholder (after the form's Init and each SetNameText). → 1 | 0
local slotHooked = setmetatable({}, { __mode = "k" })
function Crafting.showEnchantSlot()
  local form = get("form")
  local slot = type(form) == "table" and form.enchantSlot or nil
  if type(slot) ~= "table" then return 0 end
  if not slotHooked[slot] then
    slotHooked[slot] = true
    if type(slot.SetNameText) == "function" then hooksecurefunc(slot, "SetNameText", Crafting.showEnchantSlot) end
    if type(slot.Button) == "table" then WFJ.HelpTooltip.register(slot.Button, ENCHANT_TIP) end
  end
  local n = WFJ.Labels.show(SURFACE, "enchantSlot", slot.Name, nil, ENCHANT_SLOT)
  WFJ.Render.updateBanner(SURFACE)
  return n
end

-- The form's names: the recipe's output (OutputText, the item's name in its quality colour or the recipe's,
-- UpdateOutputItem; SetTextToFit sized it to the English, so it is sized again) and each required reagent slot's
-- Name ("|c…3/5 Linen Cloth|r", ProfessionsReagentSlotMixin:Update; form.reagentSlots[section] lists the slots)
-- [verified: forever blizzard_professionstemplates/blizzard_professionsrecipeschematicform.lua:767, 861–864,
-- 1353–1384; blizzard_professionsrecipereagentslot.lua:113–129, 156–252]. Slots refill when an item loads: again a
-- moment later.
local function showFormNames()
  local form = get("form")
  if type(form) ~= "table" then return end
  local out = form.OutputText
  local function refit()
    local fit = Compat.resolve("SetTextToFit")
    if type(fit) == "function" and type(out) == "table" and type(form.GetOutputItemMaxWidth) == "function" then
      local multiline = type(form.ShouldAllowMultiline) == "function" and form:ShouldAllowMultiline() or false
      fit(out, out:GetText(), form:GetOutputItemMaxWidth(), multiline)
    end
  end
  WFJ.Render.name(SURFACE, "output.name", out, RECIPE, refit)
  local sections = form.reagentSlots
  if type(sections) ~= "table" then return end
  for section, slots in pairs(sections) do
    if type(slots) == "table" then
      for i, slot in ipairs(slots) do
        if type(slot) == "table" and type(slot.Name) == "table" then
          WFJ.Render.name(SURFACE, "reagent." .. tostring(section) .. "." .. i, slot.Name, "nameitem")
        end
      end
    end
  end
end
function Crafting.showFormNames()
  showFormNames()
  local after = Compat.resolve("C_Timer.After")
  if type(after) == "function" then after(0.2, showFormNames) end
end

-- The rank bar: "Cooking 1/75" (TRADESKILL_NAME_RANK "%s %d/%d", ProfessionsRankBarMixin:Update →
-- Rank.Text:SetText, blizzard_professionsrankbar.lua:6–21, 141–143): the profession's official name, the count kept
-- (UI/NameText reads a trailing count). → 1 | 0
function Crafting.showRank()
  local n = WFJ.Render.name(SURFACE, "rank", get("rankText"), "namespell")
  WFJ.Render.updateBanner(SURFACE)
  return n
end

-- The recipe's description (Description ← C_TradeSkillUI.GetRecipeDescription(recipeID, …), UpdateRecipeDescription,
-- schematicform.lua:1461–1490): the recipe spell's description, from the spell data like its tooltip (area
-- "spells"), when the live English is the one translated (the hash check). The height is laid out again as the
-- client does (SetHeight(GetStringHeight() + 1)); the frames below are anchored to it. Cleared: the record goes.
-- → 1 | 0
local function fitDescription()
  local form = get("form")
  local fs = type(form) == "table" and form.Description or nil
  if type(fs) == "table" and type(fs.SetHeight) == "function" then
    fs:SetHeight(600)
    local height = Compat.measure(fs, "GetStringHeight")
    if height then fs:SetHeight(height + 1) end
  end
end
function Crafting.showDescription()
  local form = get("form")
  local fs = type(form) == "table" and form.Description or nil
  local info = type(form) == "table" and form.currentRecipeInfo or nil
  local id = type(info) == "table" and info.recipeID or nil
  local en = type(fs) == "table" and type(fs.GetText) == "function" and fs:GetText() or nil
  if type(id) ~= "number" or type(en) ~= "string" or en == "" then
    WFJ.SurfaceState.drop(SURFACE, "description")
    return 0
  end
  local rec = WFJ.SurfaceState.get(SURFACE, "description")
  if rec and rec.fs == fs and rec.applied ~= nil and en == rec.applied then return 1 end
  -- the live text is the one line the align gate checks the Italian's numbers against, as a tooltip's lines are
  return WFJ.Render.show(SURFACE, "description", fs, en, "spells", "spell.description", id,
    { refit = fitDescription, lines = { en } }) and 1 or 0
end

-- hooksecurefunc target (SchematicForm:Init): the words the form rewrites per recipe. → the number found.
function Crafting.onFormInit()
  Crafting.showFormNames()
  return showList(FORM_WRITTEN) + Crafting.showEnchantSlot()
end

-- hooksecurefunc target (OpenProfessionsItemFlyout(anchorTo, owner, behavior)): the flyout's two fixed words. → the
-- number found.
function Crafting.onFlyout(_, owner)
  for _, child in ipairs(WFJ.Frames.children(owner)) do
    local box = type(child) == "table" and child.HideUnownedCheckbox or nil
    if type(box) == "table" and type(child.Text) == "table" then
      return WFJ.Labels.showAll(SURFACE, { { "flyout.empty", child.Text, FLYOUT_EMPTY },
        { "flyout.hideUnowned", box.text, FLYOUT_HIDE } })
    end
  end
  return 0
end

-- GameTooltip:Show post-hook: the enchant slot's filled tooltip gets its replace hint appended. → n shown
function Crafting.onTooltipShow(tt)
  local form = get("form")
  local slot = type(form) == "table" and form.enchantSlot or nil
  if type(slot) ~= "table" or type(tt) ~= "table" or type(tt.GetOwner) ~= "function" or tt:GetOwner() ~= slot.Button
      or not (tt.GetItem and tt:GetItem()) then return 0 end
  return WFJ.HelpTooltip.appended(tt, REPLACE_TIP)
end

-- An output-log element (ScrollUtil callback, same shapes as onListRow): its item line is followed.
local logKey = WFJ.Labels.keyer("log.")
local logHooked = setmetatable({}, { __mode = "k" })
local function showLogText(fs)
  WFJ.Labels.show(SURFACE, logKey(fs), fs, nil, ENCHANTED)
  WFJ.Render.updateBanner(SURFACE)
end
function Crafting.onLogElement(a, b)
  local element = a == Crafting and b or a
  local container = type(element) == "table" and element.ItemContainer or nil
  local fs = type(container) == "table" and container.Text or nil
  if type(fs) ~= "table" or type(fs.GetText) ~= "function" then return end
  if not logHooked[fs] and type(fs.SetText) == "function" then
    logHooked[fs] = true
    hooksecurefunc(fs, "SetText", showLogText)
  end
  showLogText(fs)
end

local rowKey = WFJ.Labels.keyer("row.") -- a pooled list row's record key

-- ScrollUtil callback for a recipe list row: (owner, frame, node) on initialization, (frame, node) on the
-- existing-frames pass. Returns nothing (ForEachFrame stops at the first truthy return).
function Crafting.onListRow(a, b, c)
  local row, node = a, b
  if a == Crafting then row, node = b, c end
  if type(row) ~= "table" then return end
  local data = node
  if type(node) == "table" and type(node.GetData) == "function" then data = node:GetData() end
  if type(data) ~= "table" then return end
  if data.recipeInfo then -- the recipe's name: an official name, never a dictionary word; its skill-up icon owns a
    WFJ.Labels.forbid(row.Label) -- one-line tooltip
    WFJ.Render.name(SURFACE, rowKey(row) .. ".name", row.Label, RECIPE)
    if type(row.SkillUps) == "table" then WFJ.HelpTooltip.register(row.SkillUps, SKILL_UP) end
    return
  end
  if data.categoryInfo then
    WFJ.Labels.show(SURFACE, rowKey(row), row.ButtonText, nil, category())
  elseif data.isDivider then
    WFJ.Labels.show(SURFACE, rowKey(row), row.Label, nil, UNLEARNED)
  else
    return
  end
  WFJ.Render.updateBanner(SURFACE)
end

-- The page's OnShow (and setup): the static words, then everything a writer may already have written.
function Crafting.onShow()
  local n = showList(STATIC) + Crafting.onFormInit() + Crafting.onControls() + Crafting.showRank()
    + Crafting.showDescription() + WFJ.Labels.dropdown(SURFACE, "filter", get("filter"), FILTER)
  return n + WFJ.Labels.title(SURFACE, get("outputLog"), OUTPUT_TITLE, "outputLog.title")
end

function Crafting.release() return WFJ.Render.release(SURFACE) end

local hooked = false

-- Runs once Blizzard_Professions is loaded (now, or on its ADDON_LOADED). → true when set up.
function Crafting.setup()
  declare() -- its frames exist only now: forget what Compat memoized before
  local page = get("page")
  if hooked or type(page) ~= "table" then return false end
  hooked = true
  WFJ.Labels.forbidNames(Crafting.NEVER_TOUCH) -- its widgets exist only now (Main's registration found none)
  if type(page.ValidateControls) == "function" then
    hooksecurefunc(page, "ValidateControls", Crafting.onControls)
  end
  local form = get("form")
  if type(form) == "table" and type(form.Init) == "function" then
    hooksecurefunc(form, "Init", Crafting.onFormInit)
  end
  if type(form) == "table" and type(form.Update) == "function" then -- the required tools line
    hooksecurefunc(form, "Update", Crafting.onFormInit)
  end
  if type(form) == "table" and type(form.UpdateOutputItem) == "function" then -- the output's name, once loaded
    hooksecurefunc(form, "UpdateOutputItem", Crafting.showFormNames)
  end
  for _, method in ipairs({ "UpdateRecipeDescription", "ClearRecipeDescription" }) do
    if type(form) == "table" and type(form[method]) == "function" then
      hooksecurefunc(form, method, Crafting.showDescription)
    end
  end
  local rankBar = get("rankBar")
  if type(rankBar) == "table" and type(rankBar.Update) == "function" then
    hooksecurefunc(rankBar, "Update", Crafting.showRank)
  end
  for _, key in ipairs({ "createButton", "createAllButton" }) do
    local button = get(key)
    if type(button) == "table" then WFJ.HelpTooltip.register(button, CREATE_TIP) end
  end
  local tt = get("tooltip")
  if type(tt) == "table" and type(tt.Show) == "function" then hooksecurefunc(tt, "Show", Crafting.onTooltipShow) end
  if type(page.HookScript) == "function" then
    page:HookScript("OnShow", Crafting.onShow)
    page:HookScript("OnHide", Crafting.release)
  end
  local link = get("linkButton")
  if type(link) == "table" then WFJ.HelpTooltip.register(link, LINK) end
  if type(form) == "table" then WFJ.HelpTooltip.register(form, REQUIREMENT_TIP) end
  -- both forms are one template, so each owner of a tooltip is registered on both
  for key, tip in pairs({ firstCraftBonus = FIRST_CRAFT_TIP, inspectBonus = FIRST_CRAFT_TIP, favorite = FAVORITE_TIP,
    inspectFavorite = FAVORITE_TIP }) do
    local owner = get(key)
    if type(owner) == "table" then WFJ.HelpTooltip.register(owner, tip) end
  end
  if type(get("openFlyout")) == "function" then hooksecurefunc("OpenProfessionsItemFlyout", Crafting.onFlyout) end
  local util, box = get("scrollUtil"), get("listBox")
  if type(util) == "table" and type(util.AddInitializedFrameCallback) == "function" and type(box) == "table" then
    util.AddInitializedFrameCallback(box, Crafting.onListRow, Crafting, true)
  end
  local logBox = get("outputBox")
  if type(util) == "table" and type(util.AddInitializedFrameCallback) == "function" and type(logBox) == "table" then
    util.AddInitializedFrameCallback(logBox, Crafting.onLogElement, Crafting, true)
  end
  Crafting.onShow()
  return true
end

-- Called by Main after Compat.init, HelpTooltip.init, ButtonText.init and LoadOnDemand.init. → true when the addon
-- was already loaded and set up; false while it is waited for.
function Crafting.init()
  declare()
  local LOD = WFJ.LoadOnDemand
  if type(LOD) ~= "table" or type(LOD.when) ~= "function" then return false end
  return LOD.when(ADDON, Crafting.setup)
end
