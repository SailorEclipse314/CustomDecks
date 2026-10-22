local mod = SMODS.current_mod

mod.badge_colour = HEX("E359BE")

SMODS.Atlas{
    key = "Enhancers",
    path = "Enhancers.png",
    px = 71,
    py = 95,
}

-- Infinite Deck -------------------------------------------------------------
SMODS.Back{
    key = "Enhancers",

    loc_txt = {
        name = "Infinite Deck",
        text = {
            "Start off with",
            "{C:attention}infinite Joker slots{}"
        }
    },

    config = {
        joker_slot = 999995
    },

    unlocked = true,
    discovered = true,

    pos = { x = 1, y = 4 },

    atlas = "Enhancers", -- was "HexEnhancers", which doesn't match the atlas key above
}

-- Selection Deck ------------------------------------------------------------
-- Base card selection limit is 5; +99,995 brings it to 10,000.
local SELECTION_BONUS = 99995

SMODS.Back{
    key = "Selection",

    loc_txt = {
        name = "Selection Deck",
        text = {
            "{C:attention}+#1#{} card",
            "selection limit"
        }
    },

    config = {
        extra = { selection_bonus = SELECTION_BONUS }
    },

    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.extra.selection_bonus } }
    end,

    unlocked = true,
    discovered = true,

    pos = { x = 0, y = 4 }, -- change to wherever this deck's sprite is in Enhancers.png

    atlas = "Enhancers",

    apply = function(self, back)
        -- Newer Steamodded versions have built-in play/discard limit support,
        -- which also persists through saved runs.
        if SMODS.change_play_limit and SMODS.change_discard_limit then
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.change_play_limit(self.config.extra.selection_bonus)
                    SMODS.change_discard_limit(self.config.extra.selection_bonus)
                    return true
                end
            }))
        end
    end,
}

-- Fallback for older Steamodded versions without SMODS.change_play_limit ----
if not SMODS.change_play_limit then
    local function using_selection_deck()
        return G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect
            and G.GAME.selected_back.effect.center
            and G.GAME.selected_back.effect.center.key == "b_cd_Selection"
    end

    -- Raise the highlight limit on new runs and on loaded saves
    local start_run_ref = Game.start_run
    function Game:start_run(args)
        start_run_ref(self, args)
        if using_selection_deck() and G.hand then
            G.hand.config.highlighted_limit = 5 + SELECTION_BONUS
        end
    end

    -- Vanilla hardcodes "more than 5 cards = can't play", so override that check
    local can_play_ref = G.FUNCS.can_play
    G.FUNCS.can_play = function(e)
        if using_selection_deck() then
            if #G.hand.highlighted <= 0 or G.GAME.blind.block_play
                or #G.hand.highlighted > G.hand.config.highlighted_limit then
                e.config.colour = G.C.UI.BACKGROUND_INACTIVE
                e.config.button = nil
            else
                e.config.colour = G.C.BLUE
                e.config.button = 'play_cards_from_highlighted'
            end
            return
        end
        return can_play_ref(e)
    end
end