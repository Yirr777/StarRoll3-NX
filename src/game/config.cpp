// The settings: RecompFrontend's General, Controls, Graphics, Sound and Mods tabs, with its default bindings. Its own
// Graphics options carry what a recomp needs: Resolution and MS Anti-Aliasing (high resolution), Framerate
// (interpolation to the display's rate) and Aspect Ratio and HUD Placement (widescreen). The General tab ends with the
// board's options, Board Movement and Map Scrolling, which lib/mario-party-engine's src/board_options.cpp words and
// us.toml hooks, then Character Models (src/character_models.cpp in the engine;
// src/game/character_models.cpp swaps the models) and Message Box Text (src/window_text.cpp in the engine;
// patches/window_text.c hides the text) and the skips (src/game/skips.cpp), with New Characters hidden among them
// (src/game/party_extras.cpp: the character select changes it). The Graphics tab ends with Input Lag
// (src/input_lag.cpp in the engine), Console Grain (src/console_grain.cpp in the engine: the console's dither noise,
// off by default), Background Colors (src/background_colors.cpp in the engine) and 2D Backgrounds.

#include <filesystem>

#include "recomp.h"
#include "recompui/config.h"
#include "util/file.h"
#include "../../lib/mario-party-engine/src/board_options.h"
#include "../../lib/mario-party-engine/src/character_models.h"
#include "../../lib/mario-party-engine/src/console_grain.h"
#include "../../lib/mario-party-engine/src/default_controls.h"
#include "../../lib/mario-party-engine/src/fast_forward.h"
#include "../../lib/mario-party-engine/src/rewind.h"
#include "../../lib/mario-party-engine/src/input_lag.h"
#include "../../lib/mario-party-engine/src/background_colors.h"
#include "../../lib/mario-party-engine/src/texture_filter.h"
#include "../../lib/mario-party-engine/src/window_text.h"
#include "marioparty3.h"

#if defined(__SWITCH__)
void nx_input_set_bindings(); // switch/src/nx_input.cpp
void nx_options_add(recomp::config::Config& general, recomp::config::Config& graphics); // switch/src/nx_options.cpp
void nx_textures_add_options(recomp::config::Config& general, recomp::config::Config& graphics); // nx_textures.cpp
void nx_update_add_option(recomp::config::Config& general); // nx_update.cpp
void nx_language_add_option(recomp::config::Config& general); // nx_language.cpp
void nx_fps_add_option(recomp::config::Config& graphics); // nx_fps.cpp
#endif
#include "party_extras.h"
#include "skips.h"


namespace {
    enum class Bg2DMode {
        ZoomToFill,
        Original4x3,
        OptionCount
    };
    const std::vector<recomp::config::ConfigOptionEnumOption> bg_2d_options = {
        {Bg2DMode::ZoomToFill, "ZoomToFill", "Zoom to Fill"},
        {Bg2DMode::Original4x3, "Original4x3", "4:3"},
    };
    const std::string bg_2d_option = "bg_2d_mode";
}

extern "C" void recomp_bg_zoom_2d(uint8_t* rdram, recomp_context* ctx) {
    (void)rdram;
    auto value = recompui::config::get_graphics_config().get_option_value(bg_2d_option);
    ctx->r2 = (static_cast<Bg2DMode>(std::get<uint32_t>(value)) == Bg2DMode::ZoomToFill) ? 1 : 0;
}

void marioparty::init_config() {
    std::filesystem::path app_dir = recompui::file::get_app_folder_path();
    if (!app_dir.empty()) {
        std::filesystem::create_directories(app_dir);
    }

    recompui::config::GeneralTabOptions general_options{};
    general_options.has_rumble_strength = true;
#if defined(__SWITCH__)
    // No gyro aiming nor mouse on the console.
    general_options.has_gyro_sensitivity = false;
    general_options.has_mouse_sensitivity = false;
#else
    general_options.has_gyro_sensitivity = true;
    general_options.has_mouse_sensitivity = true;
#endif
    recomp::config::Config& general = recompui::config::create_general_tab(general_options);
    mp_board_options::add(general);
    mp_character_models::add(general);
    mp_window_text::add(general);
    mp_fast_forward::add(general);
    mp_rewind::add(general);
    mp3_skips::add(general);
    mp3_party_extras::add(general);
    mp_default_controls::set();
#if defined(__SWITCH__)
    // After the engine's defaults, which would otherwise put the game's B and the menus' Back on the right face button.
    nx_input_set_bindings();
#endif
    recompui::config::create_controls_tab();
    recomp::config::Config& graphics = recompui::config::create_graphics_tab();
    mp_texture_filter::default_nearest(graphics);
    mp_input_lag::add(graphics);
#if defined(__SWITCH__)
    // The tabs live in a vector that creating the controls and graphics tabs grows: `general` above may point at its
    // old storage by now, so it is looked up again.
    {
        recomp::config::Config& general_now = recompui::config::get_general_config();
        nx_options_add(general_now, graphics);
        nx_textures_add_options(general_now, graphics);
        nx_update_add_option(general_now);
        nx_language_add_option(general_now);
        nx_fps_add_option(graphics);
    }
#endif
    mp_console_grain::add(graphics);
    mp_background_colors::add(graphics);
    graphics.add_enum_option(
        bg_2d_option,
        "2D Backgrounds",
        "How 320x240 2D backgrounds (board events and intros) are displayed in widescreen.<br/>"
        "<b>Zoom to Fill:</b> zooms 2D backgrounds to fill the widescreen viewport. "
        "<b>4:3:</b> keeps original 4:3 pillarboxing.",
        bg_2d_options,
        Bg2DMode::ZoomToFill
    );
    recompui::config::create_sound_tab();
    recompui::config::create_mods_tab();
    recompui::config::finalize();
}
