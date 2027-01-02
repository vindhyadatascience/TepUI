using System.Diagnostics;
using System.Runtime.InteropServices;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Automation.Peers;
using Microsoft.UI.Xaml.Automation.Provider;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Documents;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Controls.Primitives;
using TepWinUI.Core;
using TepWinUI.Host;
using Windows.ApplicationModel.DataTransfer;

namespace TepWinUI.Harness;

public sealed record Scenario(string Name, Func<ulong> CreateSession, Func<HarnessContext, Task> Check);

/// <summary>Swift sessions the harness can mount, each with the live checks it must pass.</summary>
public static class Scenarios
{
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_layout_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_showcase_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_spacer_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_presentation_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_grid_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_search_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_split_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_navigation_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_inputs_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_growing_fields_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_fonts_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_lone_extra_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_turns_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_framedcontrols_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_heldsheets_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_picture_modes_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_sheet_heights_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_asset_catalog_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_menu_extra_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_field_fonts_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_paths_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_settings_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_theme_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_unavailable_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_decor_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_symbols_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_toolbar_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_a11y_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_commands_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_styles_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_motion_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_table_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_controls_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_drawing_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_real_presses_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_gestures_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_clipboard_images_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_view_pictures_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_stateflow_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_containers_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_scenes_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_longlists_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_lazy_stacks_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_longtitle_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_changes_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_layoutlabels_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_layoutplace_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_layoutheights_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_fitsheight_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_tightstack_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_launch_session();
    [DllImport("TepApp.dll", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_squares_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_fitsbuttons_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_styledtext_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_tabsidebar_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_titlemenu_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_searchbutton_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_inspector_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_textpictures_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_dialogs_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_windows_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_firstwindow_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_windowvalues_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_appservices_session();

    [DllImport("kernel32.dll")]
    private static extern uint SetThreadExecutionState(uint state);
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_resize_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_form_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_scrollto_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_scrollanchors_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_scrollstops_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_nativepage_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_sidebar_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_notifications_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_vector_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_pointer_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_pinch_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_presses_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_windowtoolbar_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_arrangements_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_passages_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_view_effects_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_files_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_clipboard_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_canvas_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_searchsuggestions_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_textediting_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_textsuggestions_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_undo_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_timers_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_keys_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_focusable_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_focusablepage_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_focusablesplit_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_cancel_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_ownscheme_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_ownschemestart_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_aspectratio_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_spokenactions_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_scenephase_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_pages_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_movingrows_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_listkeys_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_listkeyslong_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_changingpicker_session();

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_editrows_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_dragitems_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_rowdrops_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_sliders_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_fixedsize_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_stackframes_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_mapandtips_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_paddedframes_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_overlaysizes_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_paint_session();
    [DllImport("user32.dll")]
    private static extern bool SetWindowPos(nint window, nint after, int x, int y, int width, int height, uint flags);
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_short_sections_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_kept_rows_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_native_controls_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_narrow_split_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_kept_windows_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_directions_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_readingorder_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_rowlooks_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_gridcells_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_pagelooks_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_barlooks_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_windowstyles_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_zoompages_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_pointer_styles_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_menus_when_opened_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_lost_focus_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_canvas_layers_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_many_pictures_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_canvas_pictures_session();
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_windowtabs_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_columnwidths_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_firstcanvas_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_charts_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_tablemenu_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_firstgestures_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_editkeys_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_searchkey_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_paintedparts_session();
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_tabdrops_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_drafts_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_spacerpriority_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_positions_session();

    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_moved_session();

    private static readonly Dictionary<string, Scenario> All = new()
    {
        ["demo"] = new Scenario("demo", tepui_demo_create_winui_session, CheckDemoAsync),
        ["layout"] = new Scenario("layout", tepui_demo_create_winui_layout_session, CheckLayoutAsync),
        ["showcase"] = new Scenario("showcase", tepui_demo_create_winui_showcase_session, CheckShowcaseAsync),
        ["spacer"] = new Scenario("spacer", tepui_demo_create_winui_spacer_session, CheckSpacerAsync),
        ["grid"] = new Scenario("grid", tepui_demo_create_winui_grid_session, CheckGridAsync),
        ["search"] = new Scenario("search", tepui_demo_create_winui_search_session, CheckSearchAsync),
        ["notifications"] = new Scenario("notifications", tepui_demo_create_winui_notifications_session, NotificationChecks.RunAsync),
        ["sidebar"] = new Scenario("sidebar", tepui_demo_create_winui_sidebar_session, CheckSidebarAsync),
        ["vector"] = new Scenario("vector", () => { WriteStyledVector(); return tepui_demo_create_winui_vector_session(); }, CheckVectorAsync),
        ["windowtoolbar"] = new Scenario("windowtoolbar", tepui_demo_create_winui_windowtoolbar_session, CheckWindowToolbarAsync),
        ["split"] = new Scenario("split", tepui_demo_create_winui_split_session, CheckSplitAsync),
        ["inputs"] = new Scenario("inputs", tepui_demo_create_winui_inputs_session, CheckInputsAsync),
        ["growingfields"] = new Scenario("growingfields", tepui_demo_create_winui_growing_fields_session, CheckGrowingFieldsAsync),
        ["sheetheights"] = new Scenario("sheetheights", tepui_demo_create_winui_sheet_heights_session, CheckSheetHeightsAsync),
        ["assetcatalog"] = new Scenario("assetcatalog", tepui_demo_create_winui_asset_catalog_session, CheckAssetCatalogAsync),
        ["menuextra"] = new Scenario("menuextra", tepui_demo_create_winui_menu_extra_session, CheckMenuExtraAsync),
        ["picturemodes"] = new Scenario("picturemodes", () => { WriteStyledVector(); return tepui_demo_create_winui_picture_modes_session(); }, CheckPictureModesAsync),
        ["heldsheets"] = new Scenario("heldsheets", tepui_demo_create_winui_heldsheets_session, CheckHeldSheetsAsync),
        ["framedcontrols"] = new Scenario("framedcontrols", tepui_demo_create_winui_framedcontrols_session, CheckFramedControlsAsync),
        ["turns"] = new Scenario("turns", tepui_demo_create_winui_turns_session, CheckTurnsAsync),
        ["loneextra"] = new Scenario("loneextra", tepui_demo_create_winui_lone_extra_session, CheckLoneExtraAsync),
        ["windowbackground"] = new Scenario("windowbackground", tepui_demo_create_winui_window_background_session, CheckWindowBackgroundAsync),
        ["fieldfonts"] = new Scenario("fieldfonts", tepui_demo_create_winui_field_fonts_session, CheckFieldFontsAsync),
        ["fonts"] = new Scenario("fonts", tepui_demo_create_winui_fonts_session, CheckFontsAsync),
        ["paths"] = new Scenario("paths", tepui_demo_create_winui_paths_session, CheckPathsAsync),
        ["settings"] = new Scenario("settings", tepui_demo_create_winui_settings_session, CheckSettingsAsync),
        ["navigation"] = new Scenario("navigation", tepui_demo_create_winui_navigation_session, CheckNavigationAsync),
        ["theme"] = new Scenario("theme", tepui_demo_create_winui_theme_session, CheckThemeAsync),
        ["unavailable"] = new Scenario("unavailable", tepui_demo_create_winui_unavailable_session, CheckContentUnavailableAsync),
        ["decor"] = new Scenario("decor", tepui_demo_create_winui_decor_session, CheckDecorationsAsync),
        ["symbols"] = new Scenario("symbols", tepui_demo_create_winui_symbols_session, CheckSymbolsAsync),
        ["toolbar"] = new Scenario("toolbar", tepui_demo_create_winui_toolbar_session, CheckToolbarAsync),
        ["a11y"] = new Scenario("a11y", tepui_demo_create_winui_a11y_session, CheckAccessibilityAsync),
        ["commands"] = new Scenario("commands", tepui_demo_create_winui_commands_session, CheckCommandsAsync),
        ["styles"] = new Scenario("styles", () => { WriteSampleImage(); return tepui_demo_create_winui_styles_session(); }, CheckStylesAsync),
        ["table"] = new Scenario("table", tepui_demo_create_winui_table_session, CheckTableAsync),
        ["motion"] = new Scenario("motion", tepui_demo_create_winui_motion_session, CheckMotionAsync),
        ["appalerts"] = new Scenario("appalerts", tepui_demo_create_winui_appalerts_session, CheckAppAlertsAsync),
        ["presentation"] = new Scenario("presentation", tepui_demo_create_winui_presentation_session, CheckPresentationAsync),
        ["controls"] = new Scenario("controls", tepui_demo_create_winui_controls_session, CheckControlsAsync),
        ["pointer"] = new Scenario("pointer", tepui_demo_create_winui_pointer_session, CheckPointerAsync),
        ["pinch"] = new Scenario("pinch", tepui_demo_create_winui_pinch_session, CheckPinchAsync),
        ["presses"] = new Scenario("presses", tepui_demo_create_winui_presses_session, CheckPressesAsync),
        ["arrangements"] = new Scenario("arrangements", tepui_demo_create_winui_arrangements_session, CheckArrangementsAsync),
        ["passages"] = new Scenario("passages", tepui_demo_create_winui_passages_session, CheckPassagesAsync),
        ["vieweffects"] = new Scenario("vieweffects", tepui_demo_create_winui_view_effects_session, CheckViewEffectsAsync),
        ["drawing"] = new Scenario("drawing", tepui_demo_create_winui_drawing_session, CheckDrawingAsync),
        ["viewpictures"] = new Scenario("viewpictures", tepui_demo_create_winui_view_pictures_session, CheckViewPicturesAsync),
        ["realpresses"] = new Scenario("realpresses", tepui_demo_create_winui_real_presses_session, CheckRealPressesAsync),
        ["gestures"] = new Scenario("gestures", tepui_demo_create_winui_gestures_session, CheckGesturesAsync),
        ["clipboardimages"] = new Scenario("clipboardimages", tepui_demo_create_winui_clipboard_images_session, CheckClipboardImagesAsync),
        ["stateflow"] = new Scenario("stateflow", tepui_demo_create_winui_stateflow_session, CheckStateFlowAsync),
        ["containers"] = new Scenario("containers", tepui_demo_create_winui_containers_session, CheckContainersAsync),
        ["scrollto"] = new Scenario("scrollto", tepui_demo_create_winui_scrollto_session, CheckScrollToAsync),
        ["scrollanchors"] = new Scenario("scrollanchors", tepui_demo_create_winui_scrollanchors_session, CheckScrollAnchorsAsync),
        ["scrollstops"] = new Scenario("scrollstops", tepui_demo_create_winui_scrollstops_session, CheckScrollStopsAsync),
        ["nativepage"] = new Scenario("nativepage", tepui_demo_create_winui_nativepage_session, CheckNativePageAsync),
        ["form"] = new Scenario("form", tepui_demo_create_winui_form_session, CheckFormAsync),
        ["fitsbuttons"] = new Scenario("fitsbuttons", tepui_demo_create_winui_fitsbuttons_session, CheckFitsButtonsAsync),
        ["tightstack"] = new Scenario("tightstack", tepui_demo_create_winui_tightstack_session, CheckTightStackAsync),
        ["squares"] = new Scenario("squares", tepui_demo_create_winui_squares_session, CheckSquaresAsync),
        ["launch"] = new Scenario("launch", tepui_demo_create_winui_launch_session, CheckLaunchAsync),
        ["fitsheight"] = new Scenario("fitsheight", tepui_demo_create_winui_fitsheight_session, CheckFitsHeightAsync),
        ["layoutlabels"] = new Scenario("layoutlabels", tepui_demo_create_winui_layoutlabels_session, CheckLayoutLabelsAsync),
        ["layoutheights"] = new Scenario("layoutheights", tepui_demo_create_winui_layoutheights_session, CheckLayoutHeightsAsync),
        ["layoutplace"] = new Scenario("layoutplace", tepui_demo_create_winui_layoutplace_session, CheckLayoutPlaceAsync),
        ["windows"] = new Scenario("windows", tepui_demo_create_winui_windows_session, CheckWindowsAsync),
        ["firstwindow"] = new Scenario("firstwindow", tepui_demo_create_winui_firstwindow_session, CheckFirstWindowAsync),
        ["startagain"] = new Scenario("startagain", tepui_demo_create_winui_firstwindow_session, CheckStartAgainAsync),
        ["windowvalues"] = new Scenario("windowvalues", tepui_demo_create_winui_windowvalues_session, CheckWindowValuesAsync),
        ["dialogs"] = new Scenario("dialogs", tepui_demo_create_winui_dialogs_session, CheckDialogsAsync),
        ["appservices"] = new Scenario("appservices", tepui_demo_create_winui_appservices_session, CheckAppServicesAsync),
        ["styledtext"] = new Scenario("styledtext", tepui_demo_create_winui_styledtext_session, CheckStyledTextAsync),
        ["tabsidebar"] = new Scenario("tabsidebar", tepui_demo_create_winui_tabsidebar_session, CheckTabSidebarAsync),
        ["titlemenu"] = new Scenario("titlemenu", tepui_demo_create_winui_titlemenu_session, CheckTitleMenuAsync),
        ["searchbutton"] = new Scenario("searchbutton", tepui_demo_create_winui_searchbutton_session, CheckSearchButtonAsync),
        ["inspector"] = new Scenario("inspector", tepui_demo_create_winui_inspector_session, CheckInspectorAsync),
        ["textpictures"] = new Scenario("textpictures", tepui_demo_create_winui_textpictures_session, CheckTextPicturesAsync),
        ["resize"] = new Scenario("resize", tepui_demo_create_winui_resize_session, CheckResizeAsync),
        ["changes"] = new Scenario("changes", tepui_demo_create_winui_changes_session, CheckChangesAsync),
        ["longtitle"] = new Scenario("longtitle", tepui_demo_create_winui_longtitle_session, CheckLongTitleAsync),
        ["lazystacks"] = new Scenario("lazystacks", tepui_demo_create_winui_lazy_stacks_session, CheckLazyStacksAsync),
        ["longlists"] = new Scenario("longlists", tepui_demo_create_winui_longlists_session, CheckLongListsAsync),
        ["scenes"] = new Scenario("scenes", tepui_demo_create_winui_scenes_session, CheckScenesAsync),
        ["textediting"] = new Scenario("textediting", tepui_demo_create_winui_textediting_session, CheckTextEditingAsync),
        ["textsuggestions"] = new Scenario("textsuggestions", tepui_demo_create_winui_textsuggestions_session, CheckTextSuggestionsAsync),
        ["suggestionkeys"] = new Scenario("suggestionkeys", tepui_demo_create_winui_textsuggestions_session, CheckSuggestionKeysAsync),
        ["searchsuggestions"] = new Scenario("searchsuggestions", tepui_demo_create_winui_searchsuggestions_session, CheckSearchSuggestionsAsync),
        ["timers"] = new Scenario("timers", tepui_demo_create_winui_timers_session, CheckTimersAsync),
        ["keys"] = new Scenario("keys", tepui_demo_create_winui_keys_session, CheckKeysAsync),
        ["focusable"] = new Scenario("focusable", tepui_demo_create_winui_focusable_session, CheckFocusableAsync),
        ["focusablepage"] = new Scenario("focusablepage", tepui_demo_create_winui_focusablepage_session, CheckFocusablePageAsync),
        ["focusablesplit"] = new Scenario("focusablesplit", tepui_demo_create_winui_focusablesplit_session, CheckFocusableSplitAsync),
        ["cancel"] = new Scenario("cancel", tepui_demo_create_winui_cancel_session, CheckCancelAsync),
        ["ownscheme"] = new Scenario("ownscheme", tepui_demo_create_winui_ownscheme_session, CheckOwnSchemeAsync),
        ["ownschemestart"] = new Scenario("ownschemestart", tepui_demo_create_winui_ownschemestart_session, CheckOwnSchemeAtStartAsync),
        ["undokeys"] = new Scenario("undokeys", tepui_demo_create_winui_undo_session, CheckUndoKeysAsync),
        ["canvas"] = new Scenario("canvas", () => { WriteStyledVector(); return tepui_demo_create_winui_canvas_session(); }, CheckCanvasAsync),
        ["manypictures"] = new Scenario("manypictures", () => { WriteManyPictures(); return tepui_demo_create_winui_many_pictures_session(); }, CheckManyPicturesAsync),
        ["canvaslayers"] = new Scenario("canvaslayers", tepui_demo_create_winui_canvas_layers_session, CheckCanvasLayersAsync),
        ["canvaspictures"] = new Scenario("canvaspictures", () => { WriteStyledVector(); WritePixels(); return tepui_demo_create_winui_canvas_pictures_session(); }, CheckCanvasPicturesAsync),
        ["lostfocus"] = new Scenario("lostfocus", tepui_demo_create_winui_lost_focus_session, CheckLostFocusAsync),
        ["filledmenus"] = new Scenario("filledmenus", tepui_demo_create_winui_menus_when_opened_session, CheckFilledMenusAsync),
        ["shortsections"] = new Scenario("shortsections", tepui_demo_create_winui_short_sections_session, CheckShortSectionsAsync),
        ["pointerstyles"] = new Scenario("pointerstyles", tepui_demo_create_winui_pointer_styles_session, CheckPointerStylesAsync),
        ["modifierorder"] = new Scenario("modifierorder", tepui_demo_create_winui_modifierorder_session, CheckModifierOrderAsync),
        ["textlayouts"] = new Scenario("textlayouts", tepui_demo_create_winui_textlayouts_session, CheckTextLayoutsAsync),
        ["textlines"] = new Scenario("textlines", tepui_demo_create_winui_textlines_session, CheckTextLinesAsync),
        ["viewplaces"] = new Scenario("viewplaces", tepui_demo_create_winui_viewplaces_session, CheckViewPlacesAsync),
        ["everydaylists"] = new Scenario("everydaylists", tepui_demo_create_winui_everydaylists_session, CheckEverydayAsync),
        ["everydaynav"] = new Scenario("everydaynav", tepui_demo_create_winui_everydaynav_session, CheckEverydayPagesAsync),
        ["everydaycontrols"] = new Scenario("everydaycontrols", tepui_demo_create_winui_everydaycontrols_session, CheckEverydayAsync),
        ["everydayforms"] = new Scenario("everydayforms", tepui_demo_create_winui_everydayforms_session, CheckEverydayAsync),
        ["severalviews"] = new Scenario("severalviews", tepui_demo_create_winui_severalviews_session, CheckSeveralViewsAsync),
        ["chains"] = new Scenario("chains", tepui_demo_create_winui_chains_session, CheckChainsAsync),
        ["rtlwindow"] = new Scenario("rtlwindow", tepui_demo_create_winui_directions_session, CheckRightToLeftWindowAsync),
        ["directions"] = new Scenario("directions", tepui_demo_create_winui_directions_session, CheckDirectionsAsync),
        ["readingorder"] = new Scenario("readingorder", tepui_demo_create_winui_readingorder_session, CheckReadingOrderAsync),
        ["rowlooks"] = new Scenario("rowlooks", tepui_demo_create_winui_rowlooks_session, CheckRowLooksAsync),
        ["gridcells"] = new Scenario("gridcells", tepui_demo_create_winui_gridcells_session, CheckGridCellsAsync),
        ["pagelooks"] = new Scenario("pagelooks", tepui_demo_create_winui_pagelooks_session, CheckPageLooksAsync),
        ["layoutinrow"] = new Scenario("layoutinrow", tepui_demo_create_winui_layoutinrow_session, CheckLayoutInRowAsync),
        ["askedlooks"] = new Scenario("askedlooks", tepui_demo_create_winui_askedlooks_session, CheckAskedLooksAsync),
        ["barlooks"] = new Scenario("barlooks", tepui_demo_create_winui_barlooks_session, CheckBarLooksAsync),
        ["zoompages"] = new Scenario("zoompages", tepui_demo_create_winui_zoompages_session, CheckZoomPagesAsync),
        ["windowstyles"] = new Scenario("windowstyles", tepui_demo_create_winui_windowstyles_session, CheckWindowStylesAsync),
        ["keptwindows"] = new Scenario("keptwindows", tepui_demo_create_winui_kept_windows_session, CheckKeptWindowsAsync),
        ["narrowsplit"] = new Scenario("narrowsplit", tepui_demo_create_winui_narrow_split_session, CheckNarrowSplitAsync),
        ["nativecontrols"] = new Scenario("nativecontrols", tepui_demo_create_winui_native_controls_session, CheckNativeControlsAsync),
        ["keptrows"] = new Scenario("keptrows", tepui_demo_create_winui_kept_rows_session, CheckKeptRowsAsync),
        ["paint"] = new Scenario("paint", tepui_demo_create_winui_paint_session, CheckPaintAsync),
        ["drafts"] = new Scenario("drafts", tepui_demo_create_winui_drafts_session, CheckDraftsAsync),
        ["searchkey"] = new Scenario("searchkey", tepui_demo_create_winui_searchkey_session, CheckSearchKeyAsync),
        ["closeselected"] = new Scenario("closeselected", tepui_demo_create_winui_editkeys_session, CheckCloseSelectedAsync),
        ["editkeys"] = new Scenario("editkeys", tepui_demo_create_winui_editkeys_session, CheckEditKeysAsync),
        ["firstgestures"] = new Scenario("firstgestures", tepui_demo_create_winui_firstgestures_session, CheckFirstGesturesAsync),
        ["paintedparts"] = new Scenario("paintedparts", tepui_demo_create_winui_paintedparts_session, CheckPaintedPartsAsync),
        ["tabdrops"] = new Scenario("tabdrops", tepui_demo_create_winui_tabdrops_session, CheckTabDropsAsync),
        ["tablemenu"] = new Scenario("tablemenu", tepui_demo_create_winui_tablemenu_session, CheckTableMenuAsync),
        ["charts"] = new Scenario("charts", tepui_demo_create_winui_charts_session, CheckChartsAsync),
        ["firstcanvas"] = new Scenario("firstcanvas", tepui_demo_create_winui_firstcanvas_session, CheckFirstCanvasAsync),
        ["columnwidths"] = new Scenario("columnwidths", tepui_demo_create_winui_columnwidths_session, CheckColumnWidthsAsync),
        ["tabtearoff"] = new Scenario("tabtearoff", tepui_demo_create_winui_windowtabs_session, CheckTabTearOffAsync),
        ["windowtabs"] = new Scenario("windowtabs", tepui_demo_create_winui_windowtabs_session, CheckWindowTabsAsync),
        ["overlaysizes"] = new Scenario("overlaysizes", tepui_demo_create_winui_overlaysizes_session, CheckOverlaySizesAsync),
        ["paddedframes"] = new Scenario("paddedframes", tepui_demo_create_winui_paddedframes_session, CheckPaddedFramesAsync),
        ["formcards"] = new Scenario("formcards", tepui_demo_create_winui_formcards_session, CheckFormCardsAsync),
        ["mapandtips"] = new Scenario("mapandtips", tepui_demo_create_winui_mapandtips_session, CheckMapAndTipsAsync),
        ["stackframes"] = new Scenario("stackframes", tepui_demo_create_winui_stackframes_session, CheckStackFramesAsync),
        ["spokenactions"] = new Scenario("spokenactions", tepui_demo_create_winui_spokenactions_session, CheckSpokenActionsAsync),
        ["sliders"] = new Scenario("sliders", tepui_demo_create_winui_sliders_session, CheckSlidersAsync),
        ["changingpicker"] = new Scenario("changingpicker", tepui_demo_create_winui_changingpicker_session, CheckChangingPickerAsync),
        ["editrows"] = new Scenario("editrows", tepui_demo_create_winui_editrows_session, CheckEditRowsAsync),
        ["listkeyslong"] = new Scenario("listkeyslong", tepui_demo_create_winui_listkeyslong_session, CheckListKeysLongAsync),
        ["listkeys"] = new Scenario("listkeys", tepui_demo_create_winui_listkeys_session, CheckListKeysAsync),
        ["movingrows"] = new Scenario("movingrows", tepui_demo_create_winui_movingrows_session, CheckMovingRowsAsync),
        ["dragitems"] = new Scenario("dragitems", tepui_demo_create_winui_dragitems_session, CheckDragItemsAsync),
        ["rowdrops"] = new Scenario("rowdrops", tepui_demo_create_winui_rowdrops_session, CheckRowDropsAsync),
        ["pages"] = new Scenario("pages", tepui_demo_create_winui_pages_session, CheckPagesAsync),
        ["scenephase"] = new Scenario("scenephase", tepui_demo_create_winui_scenephase_session, CheckScenePhaseAsync),
        ["fixedsize"] = new Scenario("fixedsize", tepui_demo_create_winui_fixedsize_session, CheckFixedSizeAsync),
        ["aspectratio"] = new Scenario("aspectratio", tepui_demo_create_winui_aspectratio_session, CheckAspectRatioAsync),
        ["positions"] = new Scenario("positions", tepui_demo_create_winui_positions_session, CheckPositionsAsync),
        ["moved"] = new Scenario("moved", tepui_demo_create_winui_moved_session, CheckMovedAsync),
        ["spacerpriority"] = new Scenario("spacerpriority", tepui_demo_create_winui_spacerpriority_session, CheckSpacerPriorityAsync),
        ["clipboard"] = new Scenario("clipboard", tepui_demo_create_winui_clipboard_session, CheckClipboardAsync),
        ["files"] = new Scenario("files", tepui_demo_create_winui_files_session, CheckFilesAsync),
        ["filefolders"] = new Scenario("filefolders", tepui_demo_create_winui_files_session, CheckFileFoldersAsync),
    };

    public static Scenario Get(string name) =>
        All.TryGetValue(name, out var s)
            ? s
            : throw new ArgumentException($"Unknown scenario '{name}'. Known: {string.Join(", ", All.Keys)}");

    /// <summary>TepWindowToolbarDemoView: a cover that hides the title bar, over ordinary content.</summary>
    private static async Task CheckWindowToolbarAsync(HarnessContext ctx)
    {
        var frame = (FrameworkElement)ctx.Root.XamlRoot.Content;
        double TopOf(string text)
        {
            var block = ctx.TextBlockWith(text)!;
            return block.TransformToVisual(frame).TransformPoint(new Windows.Foundation.Point(0, 0)).Y;
        }
        double CoverTop() => ctx.TepElements().OfType<FrameworkElement>()
            .Where(e => e.ActualWidth >= frame.ActualWidth - 1 && e.ActualHeight >= frame.ActualHeight - 1)
            .Select(e => e.TransformToVisual(frame).TransformPoint(new Windows.Foundation.Point(0, 0)).Y).DefaultIfEmpty(double.NaN).Min();
        var title = VisualTreeDump.Walk(frame).OfType<TextBlock>().FirstOrDefault(t => t.Text.StartsWith("Tep harness", StringComparison.Ordinal));
        // scenes.icon: the program's icon is beside the title, drawn for this screen's scale.
        var icon = (title?.Parent as Panel)?.Children.OfType<Image>().FirstOrDefault();
        var picture = icon?.Source as Microsoft.UI.Xaml.Media.Imaging.WriteableBitmap;
        ctx.Expect(icon is { ActualWidth: 16, ActualHeight: 16 } && picture?.PixelWidth == (int)Math.Round(16 * ctx.Root.XamlRoot.RasterizationScale),
            $"scenes.icon: the title bar should show the program's icon ({icon?.ActualWidth}x{icon?.ActualHeight}, picture {picture?.PixelWidth})");
        ctx.Expect(picture is not null && System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(picture.PixelBuffer) is var pixels
            && pixels.Where((_, i) => i % 4 == 3).Count(a => a > 200) > pixels.Length / 16, "scenes.icon: the icon should not be blank");
        var bar = title is null ? null : VisualTreeHelper.GetParent(VisualTreeHelper.GetParent(title)) as FrameworkElement;
        ctx.Expect(bar is not null, "toolbar.window: the title bar is missing");
        if (bar is null) return;

        // Hidden: no title, and the view that ignores the safe area covers the whole window.
        ctx.Expect(bar.Opacity == 0, "toolbar.window: the title bar should be hidden");
        ctx.Expect(Math.Abs(CoverTop()) <= 1, $"toolbar.window: the cover should reach the window's top edge (top {CoverTop():F0})");
        var before = TopOf("Content");
        ctx.Expect(before >= bar.ActualHeight - 1, $"toolbar.window: other content should stay below the title bar ({before:F0})");
        await ctx.CaptureAsync("hidden");

        // Shown again: the title is back and the content has not moved.
        await ctx.InvokeButtonAsync("Uncover");
        await Task.Delay(600);
        ctx.Expect(bar.Opacity == 1, "toolbar.window: the title bar should come back");
        ctx.Expect(Math.Abs(TopOf("Content") - before) <= 1, $"toolbar.window: the content should not move ({before:F0} to {TopOf("Content"):F0})");
    }

    /// <summary>Assets/tepui-styled.svg: a green picture whose color is in a style sheet.</summary>
    private static void WriteStyledVector()
    {
        var dir = Path.Combine(AppContext.BaseDirectory, "Assets");
        Directory.CreateDirectory(dir);
        File.WriteAllText(Path.Combine(dir, "tepui-styled.svg"),
            """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 60"><style type="text/css">.st0{fill:#20C040;}</style><rect class="st0" width="80" height="60"/></svg>""");
    }

    /// <summary>Assets/tepui-pixels.png: 16 by 16 pixels in the same green.</summary>
    private static void WritePixels()
    {
        var dir = Path.Combine(AppContext.BaseDirectory, "Assets");
        Directory.CreateDirectory(dir);
        File.WriteAllBytes(Path.Combine(dir, "tepui-pixels.png"), Convert.FromBase64String(
            "iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAFklEQVR42mNQOOBAEmIY1TCqYfhqAAD82CAQyzuMjwAAAABJRU5ErkJggg=="));
    }

    /// <summary>TepPressesDemoView: clicks and drags with the mouse itself, where the window is in front.</summary>
    private static async Task CheckPressesAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("initial");
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "gestures: the harness window is not in the foreground, so the mouse was not used"); return; }

        async Task Over(string text, double by = 0)
        {
            var at = ctx.BoundsOfText(text)!.Value;
            await mouse.MoveAsync(new(at.Left + 5 + by, at.Top + at.Height / 2));
        }
        async Task Drag(string text, params double[] stops)
        {
            await Over(text);
            await mouse.LeftAsync(down: true);
            foreach (var stop in stops) await Over(text, stop);
        }

        var lines = ctx.TextBlockWith("First line to choose.\nSecond line to choose.\nThird line to choose.");
        if (lines is null) ctx.Expect(false, "text.selection: the text with three lines should be there");
        else
        {
            var place = ctx.BoundsOf(lines);
            await mouse.MoveAsync(new(place.Left + 60, place.Top + place.Height / 2));
            await mouse.DoubleClickAsync();
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
            for (var wait = 0; wait < 30 && lines.SelectedText != "Second line to choose."; wait++) await Task.Delay(100);
            ctx.Expect(lines.SelectedText == "Second line to choose.", $"text.selection: a triple click should select the line, not '{lines.SelectedText}'");
        }

        await Drag("Press here");
        await ctx.ExpectSoonAsync("Press: down", "gestures.press: a drag of no distance should be told of the press");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Press: clicked", "gestures.press: and of a release without movement");
        await Drag("Press here", 20, 40);
        await ctx.ExpectSoonAsync("Press: moving", "gestures.press: a drag should still be followed");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Press: dragged", "gestures.press: and end once");

        await Drag("Drag far");
        await mouse.LeftAsync(down: false);
        await Task.Delay(200);
        ctx.ExpectText("Far: none");
        await Drag("Drag far", 20, 40);
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Far: dragged", "gestures.press: a drag with a distance should begin with that");

        await Over("Tap twice");
        await mouse.DoubleClickAsync();
        await ctx.ExpectSoonAsync("Inner 1, around 2", "gestures.press: a double tap should count in a drag around it, which hears both clicks");

        await Drag("Push");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Buttons 1, beside 0", "gestures.press: a button in the view should have its click for itself");
        await Drag("Beside it");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Buttons 1, beside 1", "gestures.press: and the view what is beside the button");

        await Drag("Once or twice");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Taps: once", "gestures.press: one tap, where two would be another gesture");
        await Over("Once or twice");
        // What came of the two clicks, and when: only as fast as this they are one gesture.
        var clicks = new List<string>();
        var clock = System.Diagnostics.Stopwatch.StartNew();
        Microsoft.UI.Xaml.Input.PointerEventHandler Note(string what) => (_, e) =>
            clicks.Add($"{what} at {e.GetCurrentPoint(null).Timestamp / 1000 % 100000} ms, told at {clock.ElapsedMilliseconds} ms");
        var notes = new (RoutedEvent Event, Microsoft.UI.Xaml.Input.PointerEventHandler Handler)[]
        {
            (UIElement.PointerPressedEvent, Note("down")), (UIElement.PointerReleasedEvent, Note("up")),
            (UIElement.PointerCanceledEvent, Note("cancelled")), (UIElement.PointerCaptureLostEvent, Note("capture lost")),
        };
        foreach (var (of, handler) in notes) ctx.Root.AddHandler(of, handler, handledEventsToo: true);
        await mouse.DoubleClickAsync();
        await ctx.ExpectSoonAsync("Taps: twice", $"gestures.press: two taps ({string.Join("; ", clicks)})");
        foreach (var (of, handler) in notes) ctx.Root.RemoveHandler(of, handler);

        await Drag("Hold shortly");
        await ctx.ExpectSoonAsync("Short 1", "gestures.press: a long press of another length should count while the button is down");
        await mouse.LeftAsync(down: false);
        await Drag("Hold shortly", 40);
        await Task.Delay(300);
        await mouse.LeftAsync(down: false);
        ctx.ExpectText("Short 1");

        await Drag("Hold, then drag");
        await Task.Delay(400);
        await Over("Hold, then drag", 20);
        await Over("Hold, then drag", 60);
        await mouse.LeftAsync(down: false);
        await Task.Delay(200);
        var carried = ctx.Find<TextBlock>(t => t.Text.StartsWith("Carried: ", StringComparison.Ordinal))?.Text ?? "";
        ctx.Expect(int.TryParse(carried["Carried: ".Length..], out var way) && way is >= 50 and <= 61, $"gestures.press: a drag after a long press by 60, not '{carried}'");
    }

    /// <summary>TepPinchDemoView: with a touch screen that Windows pretends to have.</summary>
    private static async Task CheckPinchAsync(HarnessContext ctx)
    {
        // gestures.pinch: what two fingers do is told from where they began, and clockwise is more.
        var view = ctx.BoundsOfText("Pinch and turn")!.Value;
        var middle = new Windows.Foundation.Point(view.Left + view.Width / 2, view.Top + view.Height / 2);
        string Said(string label) => ctx.Find<TextBlock>(t => t.Text.StartsWith(label, StringComparison.Ordinal))?.Text[label.Length..] ?? "";
        async Task ExpectAsync(double turn, double spread, int ends)
        {
            if (!await ctx.PinchAsync(middle, radius: 60, turn, spread)) { ctx.Expect(false, "gestures.pinch: the fingers were not sent"); return; }
            // A busy machine is behind the fingers.
            await ctx.ExpectSoonAsync($"Ends: {ends}", "gestures.pinch: it should end with the fingers up");
            ctx.Expect(int.TryParse(Said("Angle: "), out var angle) && Math.Abs(angle - turn) <= 6, $"gestures.pinch: a turn by {turn} should be told, not '{Said("Angle: ")}'");
            var parts = Said("Size: ").Split(' ', ',');
            ctx.Expect(int.TryParse(parts[0], out var size) && Math.Abs(size - spread * 100) <= 10, $"gestures.pinch: a size of {spread * 100} should be told, not '{parts[0]}'");
            ctx.Expect(parts.Length == 4 && Math.Abs(int.Parse(parts[2]) - 160) <= 6 && Math.Abs(int.Parse(parts[3]) - 120) <= 6,
                $"gestures.pinch: it should begin in the middle, 160,120: '{Said("Size: ")}'");
        }
        await ExpectAsync(turn: 45, spread: 1.5, ends: 1);
        await ExpectAsync(turn: -30, spread: 0.7, ends: 2);
    }

    /// <summary>TepPointerDemoView: with the mouse itself, where the window is in front.</summary>
    private static async Task CheckPointerAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("initial");
        var drag = ctx.BoundsOfText("Drag here")!.Value;
        var from = new Windows.Foundation.Point(drag.Left + 5, drag.Top + 5);
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "gestures: the harness window is not in the foreground, so the mouse was not used"); return; }

        // On a scaled display the mouse stops at the next pixel, so a point more or less is right.
        void ExpectDragged()
        {
            var said = ctx.Find<TextBlock>(t => t.Text.StartsWith("Drag: ", StringComparison.Ordinal))?.Text ?? "";
            var way = said.StartsWith("Drag: secondary ", StringComparison.Ordinal) ? said["Drag: secondary ".Length..].Split(',').Select(int.Parse).ToArray() : [];
            ctx.Expect(way is [>= 39 and <= 41, >= 9 and <= 11], $"gestures.secondary-drag: a drag by 40,10 with the right button, not '{said}'");
        }
        await mouse.MoveAsync(from);
        await mouse.RightAsync(down: true);
        await mouse.MoveAsync(new(from.X + 20, from.Y + 5));
        ctx.ExpectText("Drag: moving");
        await mouse.MoveAsync(new(from.X + 40, from.Y + 10));
        await mouse.RightAsync(down: false);
        ExpectDragged();
        ctx.Expect(!ctx.PopupHasText("Menu item"), "gestures.secondary-drag: the end of a drag should open no menu");

        await mouse.MoveAsync(from);
        await mouse.RightAsync(down: true);
        await mouse.RightAsync(down: false);
        await Task.Delay(300);
        ctx.Expect(ctx.PopupHasText("Menu item"), "gestures.secondary-drag: a right click should still open the menu");
        ExpectDragged();
        await ctx.LightDismissAsync();

        var wheel = ctx.BoundsOfText("Turn here")!.Value;
        await mouse.MoveAsync(new(wheel.Left + 5, wheel.Top + 5));
        await mouse.WheelAsync(-2);
        ctx.ExpectText("Wheel: 2");
        await mouse.WheelAsync(1);
        ctx.ExpectText("Wheel: 1");

        var scroller = ctx.TepElements().OfType<ScrollViewer>().First(s => s.ScrollableHeight > 0);
        var list = ctx.BoundsOf(scroller);
        await mouse.MoveAsync(new(list.Left + 40, list.Top + 40));
        await mouse.WheelAsync(-2);
        await Task.Delay(300);
        ctx.Expect(scroller.VerticalOffset == 0, $"scroll.disabled: the wheel should do nothing (moved to {scroller.VerticalOffset:F0})");
        await ctx.InvokeButtonAsync("Unlock");
        await mouse.WheelAsync(-2);
        await Task.Delay(500);
        ctx.Expect(scroller.VerticalOffset > 0, "scroll.disabled: the wheel should scroll again");

        // gestures.long-press: the left button stays down in one place.
        var hold = ctx.BoundsOfText("Hold me: 0, let go")!.Value;
        var middle = new Windows.Foundation.Point(hold.Left + 20, hold.Top + hold.Height / 2);
        await mouse.MoveAsync(middle);
        await mouse.LeftAsync(down: true);
        ctx.ExpectText("Hold me: 0, holding");
        await Task.Delay(600);
        ctx.ExpectText("Hold me: 1, holding");
        await mouse.LeftAsync(down: false);
        ctx.ExpectText("Hold me: 1, let go");
        await mouse.LeftAsync(down: true);
        await mouse.MoveAsync(new(middle.X + 30, middle.Y));
        ctx.ExpectText("Hold me: 1, let go");
        await Task.Delay(500);
        await mouse.LeftAsync(down: false);
        await mouse.MoveAsync(middle);
        await mouse.RightAsync(down: true);
        await mouse.RightAsync(down: false);
        ctx.ExpectText("Hold me: 1, let go");

        // styles.button-pressed: a button drawn by the app shows that it is held down.
        var own = ctx.BoundsOfText("is up")!.Value;
        await mouse.MoveAsync(new(own.Left + 5, own.Top + 5));
        await mouse.LeftAsync(down: true);
        ctx.ExpectText("is down");
        await mouse.LeftAsync(down: false);
        ctx.ExpectText("is up");
    }

    private static async Task CheckVectorAsync(HarnessContext ctx)
    {
        // styles.svg-style-sheet: shapes colored by class are drawn in their colors, not in black.
        var image = ctx.Find<Microsoft.UI.Xaml.Controls.Image>(_ => true);
        if (image is null) { ctx.Expect(false, "styles.svg-style-sheet: no image"); return; }
        byte[] pixels = Array.Empty<byte>();
        for (var attempt = 0; attempt < 20; attempt++) // the picture is decoded in the background
        {
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(image);
            pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            var middle = (bitmap.PixelHeight / 2 * bitmap.PixelWidth + bitmap.PixelWidth / 2) * 4;
            pixels = pixels.Length >= middle + 4 ? pixels[middle..(middle + 4)] : Array.Empty<byte>();
            if (pixels.Length == 4 && pixels[3] == 255) break;
            await Task.Delay(100);
        }
        ctx.Expect(pixels is [> 50 and < 80, > 180 and < 205, > 20 and < 45, 255],
            $"styles.svg-style-sheet: the picture should be green (BGRA {string.Join(",", pixels)})");
    }

    /// <summary>TepSidebarFooterDemoView: a sidebar of label rows with buttons below them.</summary>
    private static async Task CheckSidebarAsync(HarnessContext ctx)
    {
        var nav = ctx.Find<NavigationView>(_ => true);
        if (nav is null) { ctx.Expect(false, "split.sidebar-native: no NavigationView"); return; }
        string Names(IList<object> items) => string.Join(",", items.OfType<NavigationViewItem>().Select(i => i.Content as string));

        // split.sidebar-native: label rows are the pane's own items, the chosen one selected.
        ctx.Expect(Names(nav.MenuItems) == "Inbox,Archive", $"split.sidebar-native: the rows should be navigation items, got '{Names(nav.MenuItems)}'");
        ctx.Expect((nav.SelectedItem as NavigationViewItem)?.Content as string == "Inbox", "split.sidebar-native: Inbox should be selected");

        var inbox = nav.MenuItems.OfType<NavigationViewItem>().First();
        ctx.Expect(inbox.InfoBadge?.Value == 12, "split.sidebar-native: the number at the row's end should be its badge");
        ctx.Expect(Equals(ToolTipService.GetToolTip(inbox), "Go to Inbox") && Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(inbox) == "place.Inbox",
            "split.sidebar-native: a row should keep its help and identifier");

        // split.sidebar-footer: buttons inset below the list are the pane's footer items.
        ctx.Expect(Names(nav.FooterMenuItems) == "Settings,Sync,Options,Add", $"split.sidebar-footer: the buttons should be footer items, got '{Names(nav.FooterMenuItems)}'");
        var footer = nav.FooterMenuItems.OfType<NavigationViewItem>().ToList();
        if (footer.Count != 4) return;
        ctx.Expect(footer[0].Icon is not null, "split.sidebar-footer: Settings should keep its symbol");
        ctx.Expect(footer[0].IsEnabled && !footer[1].IsEnabled, "split.sidebar-footer: only Sync should be disabled");
        var last = ctx.BoundsOf((NavigationViewItem)nav.MenuItems[^1]);
        ctx.Expect(IsShown(footer[0]) && ctx.BoundsOf(footer[0]).Top > last.Bottom, "split.sidebar-footer: Settings should sit below the rows");
        ctx.Expect(ctx.BoundsOf(footer[3]).Bottom > nav.ActualHeight - 60, "split.sidebar-footer: the footer should be at the bottom of the pane");

        // a11y.sidebar-width: a pane whose width the app didn't give has room for larger titles, within a third of the window.
        try
        {
            foreach (var (scale, width) in new[] { (1, 240), (2.25, Math.Max(240, Math.Min(465, nav.ActualWidth / 3))), (1, 240) })
            {
                TepWinUIApplication.ReadTextScale = () => scale;
                TepWinUIApplication.SyncAccessibility();
                await Task.Delay(300);
                ctx.Expect(Math.Abs(nav.OpenPaneLength - width) < 0.5, $"a11y.sidebar-width: at a text size of {scale} the pane should be {width:0} wide, not {nav.OpenPaneLength:0}");
            }
        }
        finally
        {
            TepWinUIApplication.ReadTextScale = TepWinUIApplication.ReadSystemTextScale;
            TepWinUIApplication.SyncAccessibility();
        }

        var passes = ctx.Renderer!.RowPasses;
        await ctx.SelectNavigationItemAsync("Settings");
        ctx.ExpectText("Settings opened: 1");
        ctx.Expect(ctx.Renderer.RowPasses == passes, $"split.sidebar-native: a change in the detail should leave the sidebar alone ({passes} -> {ctx.Renderer.RowPasses})");
        ctx.Expect((nav.SelectedItem as NavigationViewItem)?.Content as string == "Inbox", "split.sidebar-footer: a button should not take the selection");
        await ctx.SelectNavigationItemAsync("Archive");
        ctx.ExpectText("Place: Archive");

        // split.sidebar-footer: a menu of the sidebar's toolbar opens from its item.
        await ctx.SelectNavigationItemAsync("Options");
        await Task.Delay(400);
        var mute = VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<ToggleMenuFlyoutItem>().FirstOrDefault();
        ctx.Expect(mute?.Text == "Mute", "split.sidebar-footer: Options should open its menu");
        if (mute is not null)
        {
            ((IToggleProvider)new ToggleMenuFlyoutItemAutomationPeer(mute)).Toggle();
            await Task.Delay(300);
            ctx.ExpectText("Muted");
        }
        foreach (var popup in VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot)) popup.IsOpen = false;

        // split.sidebar-rail: folding leaves the rows' symbols, and the pane stays folded or open
        // as the person left it while the window changes size.
        nav.Width = 1200;
        await Task.Delay(400);
        ctx.Expect(nav.IsPaneToggleButtonVisible && nav.IsPaneOpen && nav.PaneDisplayMode == NavigationViewPaneDisplayMode.Left, "split.sidebar-rail: a wide window should show the whole pane");
        nav.IsPaneOpen = false; // what the pane's own button does
        await Task.Delay(400);
        ctx.Expect(IsShown(inbox) && inbox.ActualWidth is > 0 and < 60, $"split.sidebar-rail: a folded pane should show the symbols, got {inbox.ActualWidth:F0} wide");
        nav.Width = 1150;
        await Task.Delay(400);
        ctx.Expect(!nav.IsPaneOpen, "split.sidebar-rail: a folded pane should stay folded at another width");
        nav.Width = 800;
        await Task.Delay(400);
        ctx.Expect(nav.PaneDisplayMode == NavigationViewPaneDisplayMode.LeftCompact, "split.sidebar-rail: a narrow window should fold the pane");
        nav.Width = 1200;
        await Task.Delay(400);
        ctx.Expect(!nav.IsPaneOpen, "split.sidebar-rail: it should still be folded when the window is wide again");

        // ... and when the app updates or hides its columns.
        await ctx.SelectNavigationItemAsync("Archive");
        ctx.ExpectText("Place: Archive");
        ctx.Expect(!nav.IsPaneOpen, "split.sidebar-rail: a change of the detail should leave the pane folded");
        await ctx.SelectNavigationItemAsync("Inbox");
        await ctx.InvokeButtonAsync("Detail only");
        ctx.Expect(nav.MenuItems.Count == 0 && !nav.IsPaneOpen && nav.IsPaneToggleButtonVisible, "split.sidebar-rail: .detailOnly should hide the sidebar, and leave the button that shows it");
        await ctx.InvokeButtonAsync("Detail only");
        await Task.Delay(400);
        ctx.Expect(Names(nav.MenuItems) == "Inbox,Archive" && nav.IsPaneToggleButtonVisible && !nav.IsPaneOpen, "split.sidebar-rail: the sidebar should come back folded");
        nav.IsPaneOpen = true;
        await Task.Delay(400);

        // split.sidebar-rail: an app with a button of its own takes the platform's away.
        await ctx.InvokeButtonAsync("Own toggle");
        ctx.Expect(!nav.IsPaneToggleButtonVisible && nav.IsPaneOpen, "split.sidebar-rail: .toolbar(removing: .sidebarToggle) should remove the button");
        await ctx.InvokeButtonAsync("Own toggle");
        ctx.Expect(nav.IsPaneToggleButtonVisible, "split.sidebar-rail: the button should come back");
        nav.Width = double.NaN;
        await Task.Delay(400);

        // Only a count is a badge: InfoBadge takes no number below zero.
        await ctx.InvokeButtonAsync("Below zero");
        ctx.Expect(nav.MenuItems.Count == 0 && nav.PaneCustomContent is not null, "split.sidebar-native: a row that ends in -5 should show the list itself");
        await ctx.InvokeButtonAsync("Below zero");
        ctx.Expect(Names(nav.MenuItems) == "Inbox,Archive", "split.sidebar-native: a count should bring the items back");

        // split.sidebar-kept: NavigationView still uses items that were taken out, and throws once they're collected.
        for (var i = 0; i < 12; i++)
        {
            GC.Collect();
            await ctx.InvokeButtonAsync("Toggle previews");
        }
        ctx.Expect(Names(nav.MenuItems) == "Inbox,Archive" && nav.PaneDisplayMode == NavigationViewPaneDisplayMode.LeftCompact, "split.sidebar-kept: the items should be back after each change");

        // A row with more than a label shows the list itself, with its buttons, and back again.
        await ctx.InvokeButtonAsync("Toggle previews");
        ctx.Expect(nav.MenuItems.Count == 0 && nav.FooterMenuItems.Count == 0 && nav.PaneCustomContent is not null,
            "split.sidebar-footer: richer rows should bring back the list, without footer items");
        ctx.Expect(ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Settings") is { } hosted && IsShown(hosted),
            "split.sidebar-footer: the hosted list should keep its Settings button");
        await ctx.InvokeButtonAsync("Toggle previews");
        ctx.Expect(Names(nav.FooterMenuItems) == "Settings,Sync,Options,Add" && nav.PaneCustomContent is null, "split.sidebar-footer: label rows should bring the items back");
    }

    /// <summary>TepIntegrationDemoView (Examples/TepNativeDemo).</summary>
    private static async Task CheckDemoAsync(HarnessContext ctx)
    {
        ctx.ExpectText("Count: 0");
        ctx.ExpectText("Increment");
        ctx.ExpectText("Search");
        ctx.Expect(ctx.Find<ComboBox>(_ => true) is { Items.Count: 3 }, "expected a ComboBox with 3 theme options");
        ctx.Expect(ctx.Find<ProgressBar>(_ => true) is { Value: 0 }, "expected a ProgressBar at value 0");

        // Every rendered control should have real size; a 0x0 control is a layout bug.
        foreach (var control in ctx.TepElements().OfType<Control>().Where(IsShown))
        {
            ctx.Expect(control.ActualWidth > 0 && control.ActualHeight > 0,
                $"{control.GetType().Name} '{VisualTreeDump.TextOf(control)}' has zero size");
        }

        // SwiftUI VStack default alignment is center; TextField and linear ProgressView stretch.
        ctx.Expect(ctx.TextBlockWith("Count: 0")?.HorizontalAlignment == HorizontalAlignment.Center,
            "Text in a default VStack should be centered");
        ctx.Expect(ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Increment")?.HorizontalAlignment == HorizontalAlignment.Center,
            "Button in a default VStack should be centered");
        ctx.Expect(ctx.Find<TextBox>(_ => true)?.HorizontalAlignment == HorizontalAlignment.Stretch,
            "TextField should stretch to the VStack width");
        ctx.Expect(ctx.Root.Margin.Left == 16 && ctx.Root.Margin.Top == 16, ".padding(16) should reach the root element");

        // Click Increment exactly as an assistive technology would; the Swift @State must round-trip.
        await ctx.InvokeButtonAsync("Increment");
        ctx.ExpectText("Count: 1");
        ctx.Expect(ctx.Find<ProgressBar>(_ => true) is { Value: 1 }, "expected ProgressBar to advance to 1 after Increment");
    }

    /// <summary>
    /// TepShowcaseView (shared with the Android demo app): it must mount with every kind mapped
    /// (unmapped kinds fail the run via UnsupportedNodeRendered) and every control laid out.
    /// </summary>
    private static async Task CheckShowcaseAsync(HarnessContext ctx)
    {
        void ExpectLaidOut(string tab)
        {
            foreach (var control in ctx.TepElements().OfType<Control>().Where(IsShown))
            {
                ctx.Expect(control.ActualWidth > 0 && control.ActualHeight > 0,
                    $"[{tab}] {control.GetType().Name} '{VisualTreeDump.TextOf(control)}' has zero size");
            }
        }

        ExpectLaidOut("Overview");
        ctx.ExpectText("Async: Ready"); // .task ran and its @State write re-rendered

        var navView = ctx.Find<NavigationView>(_ => true);
        ctx.Expect(navView is not null, "TabView should render as a Fluent NavigationView");
        ctx.Expect(navView?.MenuItems.Count == 3, $"Expected 3 showcase tabs, got {navView?.MenuItems.Count}");
        // tabs.adaptive (strata-637.21): the default (sidebar-adaptable) TabView is a sidebar when
        // the window is wide and a tab bar when narrow; it never collapses behind a hamburger.
        if (navView is not null)
        {
            var wide = navView.ActualWidth >= 720;
            var expected = wide ? NavigationViewPaneDisplayMode.Left : NavigationViewPaneDisplayMode.Top;
            ctx.Expect(navView.PaneDisplayMode == expected,
                $"tabs.adaptive: a {navView.ActualWidth:F0}px-wide TabView should use {expected}, got {navView.PaneDisplayMode}");
            var items = navView.MenuItems.OfType<NavigationViewItem>().ToList();
            ctx.Expect(items.All(i => i.ActualWidth > 0 && IsShown(i)), "tabs.adaptive: every tab should be visible");
            if (ctx.BoundsOfText("Async: Ready") is { } firstLine && items.FirstOrDefault() is { } firstTab)
            {
                var tab = ctx.BoundsOf(firstTab);
                ctx.Expect(wide ? firstLine.Left >= tab.Right : firstLine.Top >= tab.Bottom,
                    "tabs.adaptive: tab content should not overlap the tabs");
            }

            // The other width class: widened past 720px, the same TabView becomes a sidebar.
            navView.Width = wide ? 600 : 900;
            await Task.Delay(400);
            var widened = wide ? NavigationViewPaneDisplayMode.Top : NavigationViewPaneDisplayMode.Left;
            ctx.Expect(navView.PaneDisplayMode == widened,
                $"tabs.adaptive: resized to {navView.Width}px the TabView should switch to {widened}, got {navView.PaneDisplayMode}");
            navView.ClearValue(FrameworkElement.WidthProperty);
            await Task.Delay(400);
        }

        foreach (var tab in new[] { "Controls", "Graphics" })
        {
            await ctx.SelectNavigationItemAsync(tab);
            await Task.Delay(300);
            await ctx.CaptureAsync(tab.ToLowerInvariant());
            ExpectLaidOut(tab);
            if (tab == "Controls") CheckControlsLayout();
        }

        // controls.toggle-row / controls.expander-width (strata-637.10): a switch Toggle is a row,
        // label leading and switch trailing; a DisclosureGroup's Expander spans its container.
        void CheckControlsLayout()
        {
            var toggle = ctx.Find<ToggleSwitch>(s => IsShown(s));
            if (toggle is not null && ctx.BoundsOfText("Enable Feature") is { } label)
            {
                var sw = ctx.BoundsOf(toggle);
                ctx.Expect(label.Right <= sw.Left && Math.Abs((label.Top + label.Bottom) / 2 - (sw.Top + sw.Bottom) / 2) <= 6,
                    $"controls.toggle-row: the label should be left of the switch on the same row (label {label}, switch {sw})");
                ctx.Expect(toggle.Header is null && toggle.OnContent is null && toggle.OffContent is null,
                    "controls.toggle-row: no header above the switch and no On/Off text");
                var expander = ctx.Find<Expander>(e => IsShown(e));
                if (expander is not null)
                {
                    var ex = ctx.BoundsOf(expander);
                    // The switch as drawn: its control has room after it for On/Off text.
                    var drawn = VisualTreeDump.Walk(toggle).OfType<Microsoft.UI.Xaml.Shapes.Rectangle>().FirstOrDefault(r => r.Name == "OuterBorder");
                    var end = drawn is null ? double.NaN : ctx.BoundsOf(drawn).Right;
                    ctx.Expect(Math.Abs(end - ex.Right) <= 2,
                        $"controls.toggle-row: the switch should end at the row's trailing edge, like the expander ({end:F0} vs {ex.Right:F0})");
                    var contentWidth = (navView?.Content as FrameworkElement)?.ActualWidth ?? ctx.BoundsOf(ctx.Root).Width;
                    ctx.Expect(ex.Width >= contentWidth - 80,
                        $"controls.expander-width: the Expander should span the content ({ex.Width:F0} of {contentWidth:F0})");
                }
                else ctx.Expect(false, "controls.expander-width: no Expander on the Controls tab");
            }
            else ctx.Expect(false, "controls.toggle-row: the 'Enable Feature' toggle is missing");
        }
        ctx.ExpectText("Shapes & Bitmap");
    }

    /// <summary>
    /// TepGridDemoView: Grid columns line up, LazyVGrid flexible/adaptive tracks, Table header,
    /// columns, row selection and sorting (docs/conformance/grids.md), checked by position.
    /// </summary>
    private static async Task CheckGridAsync(HarnessContext ctx)
    {
        const double tolerance = 2;
        Windows.Foundation.Rect? At(string text) => ctx.BoundsOfText(text);

        // grid.columns-align: 'Value' and '1' share a column that starts after the longest key.
        if (At("Key") is { } key && At("Value") is { } value && At("A much longer key") is { } longKey && At("1") is { } one)
        {
            ctx.Expect(Math.Abs(value.Left - one.Left) <= tolerance,
                $"columns-align: 'Value' and '1' should start at the same x ({value.Left:F0} vs {one.Left:F0})");
            ctx.Expect(value.Left >= longKey.Right + 12 - tolerance,
                $"columns-align: column 2 should start after the longest key plus spacing ({value.Left:F0} vs {longKey.Right:F0}+12)");
            ctx.Expect(Math.Abs(key.Left - longKey.Left) <= tolerance, "columns-align: column 1 should be leading-aligned");
            ctx.Expect(one.Top > value.Bottom, "columns-align: the second row should be below the first");
            var divider = (ctx.TextBlockWith("Key")?.Parent as Grid)?.Children.OfType<Border>().FirstOrDefault();
            ctx.Expect(divider is { Background: not null } && divider.ActualWidth >= longKey.Right - key.Left - tolerance,
                "columns-align: the Divider should be painted and span the grid's columns");
        }
        else ctx.Expect(false, "columns-align: texts missing");

        // grid.lazy.flexible-3: 7 cells in 3 columns of a 300-wide grid -> 3 rows, cell 4 under cell 1.
        if (At("Cell 1") is { } c1 && At("Cell 2") is { } c2 && At("Cell 3") is { } c3 && At("Cell 4") is { } c4 && At("Cell 7") is { } c7)
        {
            ctx.Expect(Math.Abs(c1.Top - c3.Top) <= tolerance && c2.Left > c1.Right && c3.Left > c2.Right,
                "flexible-3: cells 1-3 should share the first row, left to right");
            ctx.Expect(c4.Top > c1.Bottom && Math.Abs((c4.Left + c4.Right) / 2 - (c1.Left + c1.Right) / 2) <= tolerance,
                "flexible-3: cell 4 should start the second row under cell 1");
            ctx.Expect(c7.Top > c4.Bottom, "flexible-3: cell 7 should be on a third row");
            // Cells are centered in their column (GridItem's default alignment): (300-16)/3 = 94.7 wide.
            ctx.Expect(c1.Left > 20, $"flexible-3: 'Cell 1' should be centered in its 95-wide column, not leading (x={c1.Left:F0})");
            // Equal tracks: centers 100 apart ((300 - 2*8) / 3 + 8 = 102.7).
            var pitch = (c2.Left + c2.Right) / 2 - (c1.Left + c1.Right) / 2;
            ctx.Expect(Math.Abs(pitch - (284.0 / 3 + 8)) <= tolerance, $"flexible-3: column pitch should be ~102.7 (was {pitch:F1})");
        }
        else ctx.Expect(false, "flexible-3: cells missing");

        // grid.lazy.adaptive: minimum 80 in 300 -> 3 columns; tile 4 wraps under tile 1.
        if (At("Tile 1") is { } t1 && At("Tile 3") is { } t3 && At("Tile 4") is { } t4)
        {
            ctx.Expect(Math.Abs(t1.Top - t3.Top) <= tolerance, "adaptive: tiles 1-3 should share the first row");
            ctx.Expect(t4.Top > t1.Bottom, "adaptive: tile 4 should wrap to the second row");
        }
        else ctx.Expect(false, "adaptive: tiles missing");

        // grid.table.columns: a header row, and each cell under its column's header.
        if (At("Name") is { } nameHeader && At("Kind") is { } kindHeader && At("beta.txt") is { } beta && At("Text") is { } text)
        {
            ctx.Expect(Math.Abs(beta.Left - nameHeader.Left) <= tolerance && Math.Abs(text.Left - kindHeader.Left) <= tolerance,
                $"table.columns: cells should line up under their headers (Name {nameHeader.Left:F0}/{beta.Left:F0}, Kind {kindHeader.Left:F0}/{text.Left:F0})");
            ctx.Expect(beta.Top > nameHeader.Bottom, "table.columns: rows should be below the header");
        }
        else ctx.Expect(false, "table.columns: header or cells missing");
        await ctx.CaptureAsync("table");

        // grid.table.select: clicking a row selects it.
        var gammaRow = ctx.TextBlockWith("gamma.mov") is { } gamma
            ? FindAncestor<TepWinUI.Host.TepTapGestureHost>(gamma, _ => true)
            : null;
        if (gammaRow is not null)
        {
            await ctx.InvokeAsync(gammaRow, "table row gamma.mov");
            await Task.Delay(400);
            ctx.ExpectText("Selected: c");
        }
        else ctx.Expect(false, "table.select: row for gamma.mov missing");

        // grid.table.sort: clicking 'Name' sorts ascending (alpha first), again descending (gamma first).
        double TopOf(string t) => At(t)?.Top ?? double.NaN;
        await ctx.InvokeButtonAsync("Name");
        await Task.Delay(400);
        ctx.Expect(TopOf("alpha.png") < TopOf("beta.txt") && TopOf("beta.txt") < TopOf("gamma.mov"),
            "table.sort: first click on Name should sort ascending");
        await ctx.InvokeButtonAsync("Name");
        await Task.Delay(400);
        ctx.Expect(TopOf("gamma.mov") < TopOf("beta.txt") && TopOf("beta.txt") < TopOf("alpha.png"),
            "table.sort: second click on Name should sort descending");
        await ctx.CaptureAsync("table-sorted");
    }

    /// <summary>
    /// TepSearchDemoView: .searchable keeps the view it modifies visible under the search box
    /// (strata-637.13), and typing filters it (docs/conformance/search.md).
    /// </summary>
    private static async Task CheckSearchAsync(HarnessContext ctx)
    {
        var box = ctx.Find<AutoSuggestBox>(_ => true);
        ctx.Expect(box is not null, "search.field: a search box should be shown");
        ctx.Expect(box?.PlaceholderText == "Search fruit", $"search.field: prompt should be 'Search fruit' (was '{box?.PlaceholderText}')");

        // search.content-visible: the modified view (count and rows) renders under the box.
        ctx.ExpectText("Matches: 5");
        ctx.ExpectText("Banana");
        if (box is not null && ctx.BoundsOfText("Matches: 5") is { } count)
        {
            var b = ctx.BoundsOf(box);
            ctx.Expect(b.Bottom <= count.Top + 1, $"search.content-visible: content should sit below the box ({b.Bottom:F0} vs {count.Top:F0})");
            if (ctx.BoundsOfText("Banana") is { } fruitRow)
                ctx.Expect(Math.Abs(b.Left - fruitRow.Left) < 1.5, $"search.field: the box should line up with the rows ({b.Left:F0} vs {fruitRow.Left:F0})");
            ctx.Expect(b.Width >= 200, $"search.field: the box should take the available width (was {b.Width:F0})");
        }
        await ctx.CaptureAsync("initial");

        // search.filter: typing 'ap' leaves Apple, Apricot and Grape.
        var input = box is null ? null : VisualTreeDump.Walk(box).OfType<TextBox>().FirstOrDefault();
        if (input is not null)
        {
            await ctx.SetTextAsync(input, "ap", "search box");
            await Task.Delay(500);
            ctx.ExpectText("Matches: 3");
            ctx.Expect(!ctx.HasText("Banana") && ctx.HasText("Apricot"), "search.filter: rows should be filtered to the query");
            await ctx.CaptureAsync("filtered");

            // search.submit: what Return and the magnifying glass do, right after the typing.
            ctx.Expect(!ctx.HasText("Searched for ap"), "search.submit: typing alone submits nothing");
            input.Text = "gr";
            var glass = VisualTreeDump.Walk(box!).OfType<Button>().FirstOrDefault(b => b.Name == "QueryButton");
            ctx.Expect(glass is not null, "search.submit: the box has no magnifying glass to press");
            if (glass is not null) await ctx.InvokeAsync(glass, "magnifying glass");
            await Task.Delay(500);
            ctx.ExpectText("Searched for gr");
            ctx.ExpectText("Matches: 1");
        }
        else ctx.Expect(false, "search.filter: the box has no text input");
    }

    /// <summary>
    /// TepSplitViewDemoView: a NavigationSplitView sidebar List wrapped in a Group with
    /// .navigationTitle/.toolbar shows its rows, and choosing one drives the detail column
    /// (strata-637.12, docs/conformance/split-view.md).
    /// </summary>
    private static async Task CheckSplitAsync(HarnessContext ctx)
    {
        // split.sidebar-items: all three categories are visible in the sidebar.
        foreach (var name in new[] { "Food", "Drinks", "Desserts" }) ctx.ExpectText(name);
        ctx.ExpectText("Pick a category");
        ctx.Expect(ctx.HasText("Cart (0)"), "split.toolbar: the sidebar's toolbar button should be visible");
        // split.toolbar (strata-637.20): the .primaryAction button sits above the rows, at the sidebar's trailing edge.
        if (ctx.BoundsOfText("Cart (0)") is { } cart && ctx.BoundsOfText("Food") is { } sidebarRow &&
            ctx.BoundsOfText("Pick a category") is { } detailText)
        {
            ctx.Expect(cart.Bottom <= sidebarRow.Top, "split.toolbar: the Cart button should be above the sidebar rows");
            ctx.Expect(cart.Left > sidebarRow.Right && cart.Right <= detailText.Left,
                $"split.toolbar: the Cart button should be at the sidebar's trailing edge ({cart.Left:F0}-{cart.Right:F0})");
        }
        // split.title (strata-637.6): the sidebar's .navigationTitle heads the sidebar.
        if (ctx.BoundsOfText("Menu") is { } menuTitle && ctx.BoundsOfText("Food") is { } firstRow)
        {
            ctx.Expect(menuTitle.Bottom <= firstRow.Top + 1, "split.title: 'Menu' should sit above the sidebar rows");
        }
        else ctx.Expect(false, "split.title: the sidebar title 'Menu' is not shown");
        if (ctx.BoundsOfText("Food") is { } food && ctx.BoundsOfText("Pick a category") is { } detail)
        {
            ctx.Expect(food.Right <= detail.Left, $"split.columns: the sidebar should be left of the detail ({food.Right:F0} vs {detail.Left:F0})");
            var rootBounds = ctx.BoundsOf(ctx.Root);
            ctx.Expect(detail.Top > rootBounds.Height / 4 && detail.Left > food.Right + 40,
                $"split.columns: a non-greedy detail view should be centered in its column (at {detail.Left:F0},{detail.Top:F0})");
        }
        await ctx.CaptureAsync("initial");

        // split.sidebar-hides: a list of its own has no symbols to fold to, so the button hides it and tells the app.
        var pane = ctx.Find<NavigationView>(_ => true)!;
        Button? Toggle() => VisualTreeDump.Walk(pane).OfType<Button>().FirstOrDefault(b => b.Name == "TogglePaneButton" && b.ActualWidth > 0);
        if (Toggle() is { } toggle)
        {
            var before = (Button: ctx.BoundsOf(toggle), Detail: ctx.BoundsOfText("Pick a category")!.Value.Left);
            await ctx.InvokeAsync(toggle, "the sidebar's button");
            await ctx.ExpectSoonAsync("Sidebar hidden", "split.sidebar-hides: the app should know that its sidebar is hidden");
            await Task.Delay(400);
            ctx.Expect(!ctx.HasText("Desserts") && !ctx.HasText("Cart (0)") && !pane.IsPaneOpen, "split.sidebar-hides: the sidebar should be gone");
            ctx.Expect(ctx.BoundsOfText("Pick a category")!.Value.Left < before.Detail - 60, "split.sidebar-hides: the detail should get its room");
            ctx.Expect(ctx.BoundsOfText("Pick a category")!.Value.Top > ctx.BoundsOf(ctx.Root).Height / 4, "split.sidebar-hides: the detail should still be centered");
            ctx.Expect(Toggle() is { } still && Math.Abs(ctx.BoundsOf(still).Left - before.Button.Left) < 1.5 && Math.Abs(ctx.BoundsOf(still).Top - before.Button.Top) < 1.5,
                "split.sidebar-hides: the button should stay where it was");
            await ctx.CaptureAsync("hidden");
            if (Toggle() is { } shows) await ctx.InvokeAsync(shows, "the sidebar's button");
            await ctx.ExpectSoonAsync("Sidebar shown", "split.sidebar-hides: and that it is back");
            await Task.Delay(400);
            ctx.Expect(ctx.HasText("Desserts") && pane.IsPaneOpen && Math.Abs(ctx.BoundsOfText("Pick a category")!.Value.Left - before.Detail) < 1.5, "split.sidebar-hides: the sidebar should be back as it was");
        }
        else ctx.Expect(false, "split.sidebar-hides: the sidebar has no button");

        // split.select: choosing 'Drinks' updates the selection binding and the detail column.
        var drinks = ctx.TextBlockWith("Drinks");
        var row = drinks is null ? null
            : (UIElement?)FindAncestor<ListViewItem>(drinks, _ => true) ?? FindAncestor<ButtonBase>(drinks, _ => true);
        if (row is not null)
        {
            if (row is ListViewItem lvi && ItemsControl.ItemsControlFromItemContainer(lvi) is ListViewBase list)
            {
                list.SelectedItem = list.ItemFromContainer(lvi);
                await Task.Delay(150);
            }
            else await ctx.InvokeAsync(row, "sidebar row Drinks");
            await Task.Delay(400);
            ctx.ExpectText("Showing Drinks");

            // split.rows: rows span the sidebar with leading labels; only the selected one is filled.
            Button? RowOf(string label) => ctx.TextBlockWith(label) is { } t ? FindAncestor<Button>(t, _ => true) : null;
            if (RowOf("Food") is { } foodRow && RowOf("Drinks") is { } drinksRow && RowOf("Desserts") is { } dessertsRow)
            {
                var f = ctx.BoundsOf(foodRow); var d = ctx.BoundsOf(dessertsRow);
                ctx.Expect(Math.Abs(f.Width - d.Width) <= 1 && f.Width >= 150,
                    $"split.rows: rows should share the sidebar's width (Food {f.Width:F0}, Desserts {d.Width:F0})");
                foreach (var (label, rowBounds) in new[] { ("Food", f), ("Desserts", d) })
                {
                    var start = ctx.BoundsOfText(label)!.Value.X - rowBounds.X;
                    ctx.Expect(start < 80, $"split.rows: row labels should be leading-aligned ({label} starts {start:F0} into its row)");
                }
                bool Filled(Button b) => b.Background is not SolidColorBrush { Color.A: 0 };
                ctx.Expect(Filled(drinksRow) && !Filled(foodRow) && !Filled(dessertsRow),
                    "split.rows: only the selected row (Drinks) should be highlighted");
            }
            else ctx.Expect(false, "split.rows: sidebar rows are not buttons");
            await ctx.CaptureAsync("selected");

            // split.push: a link in the detail pushes onto that column; Back returns to it as it was.
            await ctx.InvokeButtonAsync("Notes (0)");
            await ctx.InvokeButtonAsync("Open Drinks");
            ctx.ExpectText("Inside Drinks");
            ctx.ExpectText("Drinks page");
            ctx.Expect(!ctx.HasText("Showing Drinks") && ctx.HasText("Desserts"), "split.push: the page should replace the detail only");
            await ctx.CaptureAsync("pushed");
            Button? Back() => ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Back" && b.Visibility == Visibility.Visible);
            if (Back() is { } back) await ctx.InvokeAsync(back, "Back");
            else ctx.Expect(false, "split.push: the pushed page has no Back button");
            ctx.ExpectText("Showing Drinks");
            ctx.Expect(ctx.HasText("Notes (1)"), "split.push: the detail should keep its state under a pushed page");
            await ctx.InvokeButtonAsync("Open Drinks");
            if (RowOf("Food") is { } food2) await ctx.InvokeAsync(food2, "sidebar row Food");
            await Task.Delay(200);
            ctx.Expect(ctx.HasText("Showing Food") && !ctx.HasText("Inside Drinks") && Back() is null,
                "split.push: a new selection should show its detail, without the pushed page");
        }
        else ctx.Expect(false, "split.select: no selectable row for 'Drinks'");
    }

    /// <summary>InputsDemoView: what a password field and the pickers of dates and colors tell the app.</summary>
    private static async Task CheckInputsAsync(HarnessContext ctx)
    {
        static string NameOf(UIElement view) => FrameworkElementAutomationPeer.CreatePeerForElement(view).GetName();

        // controls.secure-field: it hides what is typed, tells the app, and Return submits.
        var password = ctx.Find<PasswordBox>(_ => true)!;
        ctx.Expect(password.PasswordRevealMode != PasswordRevealMode.Visible, "controls.secure-field: the text should be hidden");
        password.Password = "swordfish";
        await ctx.ExpectSoonAsync("Secret swordfish, sent nothing", "controls.secure-field: the app should get what is typed");
        password.Focus(FocusState.Programmatic);
        await Task.Delay(150);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Enter);
        await ctx.ExpectSoonAsync("Secret swordfish, sent swordfish", "controls.submit: Return should submit");

        // controls.date-picker: the day and the time, in this time zone, and the app's range.
        CalendarDatePicker Day(string name) => ctx.Find<CalendarDatePicker>(d => d.Visibility == Visibility.Visible && AutomationProperties.GetName(d) == name)!;
        TimePicker Time(string name) => ctx.Find<TimePicker>(d => d.Visibility == Visibility.Visible && AutomationProperties.GetName(d) == name)!;
        var (day, time) = (Day("Meeting"), Time("Meeting"));
        ctx.ExpectText("Meeting 3/14 9:30, any 3/14 9:30");
        ctx.Expect(day?.Date?.LocalDateTime.Date == new DateTime(2026, 3, 14) && time?.Time == new TimeSpan(9, 30, 0), $"controls.date-picker: it should show the app's day and time ({day?.Date}, {time?.Time})");
        if (day is null || time is null) return;
        ctx.Expect(day.MinDate.LocalDateTime.Date == new DateTime(2026, 3, 5) && day.MaxDate.LocalDateTime.Date == new DateTime(2026, 3, 25), $"controls.date-picker: the days should end with the range ({day.MinDate} to {day.MaxDate})");
        ctx.Expect(Math.Abs(ctx.BoundsOf(day).Bottom - ctx.BoundsOf(time).Bottom) < 1.5 && ctx.BoundsOf(time).Left > ctx.BoundsOf(day).Right, "controls.date-picker: the time should be beside the day");
        ctx.ExpectText("Meeting");
        day.Date = new DateTimeOffset(new DateTime(2026, 3, 20));
        await ctx.ExpectSoonAsync("Meeting 3/20 9:30, any 3/14 9:30", "controls.date-picker: a chosen day should keep the time");
        time.Time = new TimeSpan(16, 45, 0);
        await ctx.ExpectSoonAsync("Meeting 3/20 16:45, any 3/14 9:30", "controls.date-picker: a chosen time should keep the day");
        await ctx.InvokeButtonAsync("Next day");
        ctx.Expect(day.Date?.LocalDateTime.Date == new DateTime(2026, 3, 21), $"controls.date-picker: it should follow the app ({day.Date})");
        day.Date = null; // a second click on the chosen day
        await Task.Delay(150);
        ctx.Expect(day.Date?.LocalDateTime.Date == new DateTime(2026, 3, 21), "controls.date-picker: a date should always be chosen");
        day.Date = new DateTimeOffset(new DateTime(2026, 3, 25));
        time.Time = new TimeSpan(20, 0, 0);
        await ctx.ExpectSoonAsync("Meeting 3/25 18:0, any 3/14 9:30", "controls.date-picker: a time past the range's end should become its end");
        ctx.Expect(time.Time == new TimeSpan(18, 0, 0), $"controls.date-picker: and the control should show that ({time.Time})");
        ctx.Expect(Day("Any day") is not null && Time("Any day") is null && Day("Any time") is null && Time("Any time") is not null, "controls.date-picker: .date has no time and .hourAndMinute no day");
        await ctx.CaptureAsync("dates");

        // controls.color-picker: a button in the app's color, whose palette tells the app.
        var well = ctx.Find<DropDownButton>(b => NameOf(b) == "Ink");
        Windows.UI.Color? Shown() => (well?.Content as Border)?.Background is SolidColorBrush brush ? brush.Color : null;
        ctx.Expect(Shown() == Windows.UI.Color.FromArgb(255, 255, 0, 0), $"controls.color-picker: the button should have the app's color ({Shown()})");
        if ((well?.Flyout as Flyout)?.Content is ColorPicker palette)
        {
            ctx.Expect(palette.Color == Windows.UI.Color.FromArgb(255, 255, 0, 0) && !palette.IsAlphaEnabled, "controls.color-picker: the palette should start with it, without opacity");
            palette.Color = Windows.UI.Color.FromArgb(255, 0, 0, 255);
            await ctx.ExpectSoonAsync("Color blue", "controls.color-picker: the app should get the chosen color");
            ctx.Expect(Shown() == Windows.UI.Color.FromArgb(255, 0, 0, 255), "controls.color-picker: the button should have the chosen color");
            await ctx.InvokeButtonAsync("Red again");
            ctx.Expect(Shown() == Windows.UI.Color.FromArgb(255, 255, 0, 0) && palette.Color == Shown(), "controls.color-picker: it should follow the app");
        }
        else ctx.Expect(false, "controls.color-picker: no palette");

        // controls.multi-date: a press chooses a day, and a second one takes it back.
        async Task PressDayAsync(int number)
        {
            // Its number is what is seen, and the whole date what a screen reader says.
            var view = ctx.Find<TepTapGestureHost>(h => VisualTreeDump.Walk(h).OfType<TextBlock>().Any(t => t.Text == $"{number}") && NameOf(h).Contains("2026", StringComparison.Ordinal));
            ctx.Expect(view is not null, $"controls.multi-date: no day {number}");
            if (view is not null) await ctx.InvokeAsync(view, $"day {number}");
        }
        // layout.grid.fills: a text that takes its column's width is in the middle of it, as the days below are.
        var (letter, wednesday) = (ctx.BoundsOfText("W"), ctx.BoundsOfText("18"));
        ctx.Expect(letter is { } w && wednesday is { } d && Math.Abs((w.Left + w.Right) - (d.Left + d.Right)) / 2 < 1.5, $"layout.grid.fills: the weekday should be above its days ({letter}, {wednesday})");
        ctx.ExpectText("Days 14");
        await PressDayAsync(20);
        await ctx.ExpectSoonAsync("Days 14 20", "controls.multi-date: a press should choose a day");
        await PressDayAsync(14);
        await ctx.ExpectSoonAsync("Days 20", "controls.multi-date: a press on a chosen day should take it back");
        await ctx.CaptureAsync("inputs");
    }

    /// <summary>SheetHeightsDemoView: .presentationDetents.</summary>
    private static async Task CheckSheetHeightsAsync(HarnessContext ctx)
    {
        async Task<double> HeightAsync(string text)
        {
            await Task.Delay(500);
            var dialog = ctx.OpenDialog();
            var border = dialog is null ? null : VisualTreeDump.Walk(dialog).OfType<FrameworkElement>().FirstOrDefault(e => e.Name == "BackgroundElement");
            ctx.Expect(border is not null && ctx.AllIncludingPopups().OfType<TextBlock>().Any(t => t.Text == text), $"present.sheet.height: no sheet with '{text}'");
            return border?.ActualHeight ?? 0;
        }
        await ctx.InvokeButtonAsync("Show low");
        var low = await HeightAsync("In the low sheet");
        ctx.Expect(Math.Abs(low - 320) < 5, $"present.sheet.height: a sheet should be as high as .height says ({low})");
        await ctx.CaptureAsync("low");
        await ctx.InvokePopupButtonAsync("Change height");
        var tall = await HeightAsync("In the low sheet");
        var most = ctx.Root.XamlRoot.Size.Height;
        ctx.Expect(tall > 320 + 50 && tall < most, $"present.sheet.height: but not higher than the window ({tall} of {most})");
        await ctx.InvokePopupButtonAsync("Change height");
        ctx.Expect(Math.Abs(await HeightAsync("In the low sheet") - 320) < 5, "present.sheet.height: and as before again");
        await ctx.InvokePopupButtonAsync("Close low");
        await Task.Delay(500);
        await ctx.InvokeButtonAsync("Show half");
        var half = await HeightAsync("In the half sheet");
        ctx.Expect(half is > 50 and < 200, $"present.sheet.height: with parts of a screen only, a sheet fits its content ({half})");
        await ctx.InvokePopupButtonAsync("Close half");
        await Task.Delay(400);

        // .presentationSizing. The dialog's border adds up to 4 points.
        async Task<(double Width, double Height)> SizeAsync()
        {
            var height = await HeightAsync("In the sized sheet");
            return (VisualTreeDump.Walk(ctx.OpenDialog()!).OfType<FrameworkElement>().First(e => e.Name == "BackgroundElement").ActualWidth, height);
        }
        var window = ctx.Root.XamlRoot.Size;
        await ctx.InvokeButtonAsync("Show sized");
        var form = await SizeAsync();
        ctx.Expect(Math.Abs(form.Width - 520) < 5 && Math.Abs(form.Height - Math.Min(560, window.Height - 64)) < 5, $"present.sheet.sizing: a sheet sized as a form should be 520 by 560 ({form})");
        await ctx.CaptureAsync("form");
        await ctx.InvokePopupButtonAsync("As a page");
        var page = await SizeAsync();
        ctx.Expect(Math.Abs(page.Width - Math.Min(840, window.Width - 64)) < 5 && page.Height is > 100 and < 350, $"present.sheet.sizing: one as wide as a page should be 840 wide, and fit its content's height ({page})");
        await ctx.InvokePopupButtonAsync("As its content");
        var fitted = await SizeAsync();
        ctx.Expect(fitted.Width is > 60 and < 400 && Math.Abs(fitted.Height - page.Height) < 2, $"present.sheet.sizing: a fitted sheet should be as large as its content ({fitted})");
        await ctx.CaptureAsync("fitted");
        await ctx.InvokePopupButtonAsync("As usual");
        var usual = await SizeAsync();
        ctx.Expect(usual.Width is > 435 and < 645, $"present.sheet.sizing: and without a size as usual ({usual})");
        await ctx.InvokePopupButtonAsync("Close sized");
        await Task.Delay(400);
    }

    /// <summary>AssetCatalogDemoView: the pictures of Harness.xcassets for each appearance, in points, and a color.</summary>
    private static async Task CheckAssetCatalogAsync(HarnessContext ctx)
    {
        async Task<(int Red, int Green, int Blue)> ColorOfAsync(string id)
        {
            var view = Identified(ctx, id)!;
            for (var attempt = 0; ; attempt++) // pictures are decoded in the background
            {
                var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
                await bitmap.RenderAsync(view);
                var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
                var middle = (bitmap.PixelHeight / 2 * bitmap.PixelWidth + bitmap.PixelWidth / 2) * 4;
                if (pixels.Length > middle + 3 && pixels[middle + 3] == 255) return (pixels[middle + 2], pixels[middle + 1], pixels[middle]);
                if (attempt == 20) return default;
                await Task.Delay(100);
            }
        }
        foreach (var (id, width, height, color) in new[]
            { ("light", 20, 20, (0x20, 0xC0, 0x40)), ("dark", 20, 20, (0x20, 0x40, 0xC0)), ("stretched", 60, 30, (0x20, 0xC0, 0x40)), ("color", 40, 40, (0xE0, 0x60, 0x20)) })
        {
            if (Identified(ctx, id) is null) { ctx.Expect(false, $"styles.asset-catalog: no '{id}'"); continue; }
            var seen = await ColorOfAsync(id);
            ctx.Expect(Math.Abs(seen.Red - color.Item1) + Math.Abs(seen.Green - color.Item2) + Math.Abs(seen.Blue - color.Item3) < 8, $"styles.asset-catalog: '{id}' should be {color}, not {seen}");
            var size = ctx.BoundsOf(Identified(ctx, id)!);
            ctx.Expect(Math.Abs(size.Width - width) < 1 && Math.Abs(size.Height - height) < 1, $"styles.asset-catalog: '{id}' should have its size in points, {width} by {height} ({size.Width} by {size.Height})");
        }
        await ctx.CaptureAsync("assets");
    }

    /// <summary>MenuExtraDemoApp: a MenuBarExtra, which is a menu of the window's menu bar here.</summary>
    private static async Task CheckMenuExtraAsync(HarnessContext ctx)
    {
        const uint keyDown = 0x100, keyUp = 0x101;
        const int enter = 0x0D, escape = 0x1B, right = 0x27, down = 0x28;
        TepTrayIcon? Icon(string title) => TepTrayIcon.Shown.FirstOrDefault(i => i.Title == title);
        static bool HasTaskbar() => FindWindowExW(0, 0, "Shell_TrayWnd", null) != 0;
        // The menu is Windows' own (#32768). It hears the keys that its owner is sent, so this needs no window in front.
        static nint Menu()
        {
            for (nint at = 0; (at = FindWindowExW(0, at, "#32768", null)) != 0;)
            {
                NativeInput.GetWindowThreadProcessId(at, out var process);
                if (process == Environment.ProcessId && IsWindowVisible(at)) return at;
            }
            return 0;
        }
        async Task UseMenuAsync(string title, params int[] keys)
        {
            if (Icon(title) is not { } icon) { ctx.Expect(false, $"commands.menu-extra: no icon '{title}'"); return; }
            icon.Click(isRight: true);
            for (var i = 0; i < 40 && Menu() == 0; i++) await Task.Delay(50);
            ctx.Expect(Menu() != 0, $"commands.menu-extra: a right-click on '{title}' should open its menu");
            var owner = FindWindowExW(0, 0, "TepUITrayIcons", null);
            for (nint at = 0; (at = FindWindowExW(0, at, "TepUITrayIcons", null)) != 0;)
            {
                NativeInput.GetWindowThreadProcessId(at, out var process);
                if (process == Environment.ProcessId) owner = at;
            }
            foreach (var key in keys)
            {
                PostMessageW(owner, keyDown, key, 0);
                PostMessageW(owner, keyUp, key, 0);
                await Task.Delay(80);
            }
            for (var i = 0; i < 40 && Menu() != 0; i++) await Task.Delay(50);
            ctx.Expect(Menu() == 0, $"commands.menu-extra: the menu of '{title}' should have closed");
        }

        ctx.Expect(ctx.Find<MenuBar>(_ => true)?.Items.Select(i => i.Title).SequenceEqual(new[] { "Edit", "Tools", "Window" }) == true, $"commands.menu-extra: the window's menu bar should have all but the extras, not {string.Join(", ", ctx.Find<MenuBar>(_ => true)?.Items.Select(i => i.Title) ?? Array.Empty<string>())}");
        ctx.Expect(TepTrayIcon.Shown.Count == 2, $"commands.menu-extra: there should be two icons, not {TepTrayIcon.Shown.Count}");
        if (HasTaskbar()) ctx.Expect(Icon("Kettle")?.IsInTaskbar == true, "commands.menu-extra: Windows should have the icon in its taskbar");
        else HarnessApp.Log("menuextra: there is no taskbar here");
        var rows = Icon("Kettle")?.Rows() ?? new List<TepTrayIcon.Row>();
        var said = string.Join(" ", rows.Select(r => r.IsLine ? "|" : r.Title + (r.IsOn ? "+" : "") + (r.IsEnabled ? "" : "-") + (r.Rows is { } inner ? "(" + string.Join(",", inner.Select(x => x.Title + (x.IsOn ? "+" : ""))) + ")" : "")));
        ctx.Expect(said == "Pour Hot | Size(Small+,Large) More(Drain & Clean) Off-", $"commands.menu-extra: what is in the menu: {said}");

        await UseMenuAsync("Kettle", down, enter);
        await ctx.ExpectSoonAsync("Poured 1", "commands.menu-extra: its button should act");
        await UseMenuAsync("Kettle", down, down, enter);
        await ctx.ExpectSoonAsync("Hot, size 0", "commands.menu-extra: its toggle should switch");
        await UseMenuAsync("Kettle", down, down, down, right, down, enter);
        await ctx.ExpectSoonAsync("Hot, size 1", "commands.menu-extra: its picker should choose");
        ctx.Expect(Icon("Kettle")!.Rows()[1].IsOn && Icon("Kettle")!.Rows()[3].Rows![1].IsOn, "commands.menu-extra: the menu should show the new choices");
        await UseMenuAsync("Kettle", escape);
        await ctx.CaptureAsync("extra");

        // It is there for when the window isn't.
        var window = (Microsoft.UI.Windowing.OverlappedPresenter)ctx.Window!.AppWindow.Presenter;
        window.Minimize();
        await Task.Delay(400);
        await UseMenuAsync("Kettle", down, enter);
        window.Restore();
        await Task.Delay(400);
        await ctx.ExpectSoonAsync("Poured 2", "commands.menu-extra: its button should act while the window is minimized");

        // .menuBarExtraStyle(.window): a click opens the window.
        var before = TepWinUIApplication.OpenWindows.Count();
        Icon("Timer")?.Click(isRight: false);
        for (var i = 0; i < 40 && TepWinUIApplication.OpenWindows.Count() == before; i++) await Task.Delay(50);
        ctx.Expect(TepWinUIApplication.OpenWindows.Count() == before + 1 && Menu() == 0, "commands.menu-extra: a click on 'Timer' should open its window");
        await Task.Delay(500);
        ctx.Expect(TepTrayIcon.Shown.Count == 2, $"commands.menu-extra: another window shouldn't bring more icons ({TepTrayIcon.Shown.Count})");
        TepWinUIApplication.OpenWindows.FirstOrDefault(w => !ReferenceEquals(w, ctx.Window))?.Close();
        await Task.Delay(300);

        async Task SwitchAsync()
        {
            var toggle = ctx.All().OfType<FrameworkElement>().First(e => FrameworkElementAutomationPeer.CreatePeerForElement(e)?.GetPattern(PatternInterface.Toggle) is IToggleProvider);
            ((IToggleProvider)FrameworkElementAutomationPeer.CreatePeerForElement(toggle).GetPattern(PatternInterface.Toggle)).Toggle();
            await Task.Delay(300);
        }
        var icon = Icon("Kettle");
        await SwitchAsync();
        var gone = System.Diagnostics.Stopwatch.StartNew();
        while (icon?.IsInTaskbar == true && gone.ElapsedMilliseconds < 5000) await Task.Delay(50);
        HarnessApp.Log($"menuextra: the taskbar let go of the icon after {gone.ElapsedMilliseconds} ms");
        ctx.Expect(Icon("Kettle") is null && icon?.IsInTaskbar == false, $"commands.menu-extra: it should go when it isn't inserted (known {Icon("Kettle") is not null}, in the taskbar {icon?.IsInTaskbar})");
        await SwitchAsync();
        ctx.Expect(Icon("Kettle") is not null, "commands.menu-extra: and come back");
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern nint FindWindowExW(nint parent, nint after, string? type, string? title);
    [DllImport("user32.dll")] private static extern bool IsWindowVisible(nint window);

    /// <summary>PictureModesDemoView: caps, tiles, sharp pixels and templates.</summary>
    private static async Task CheckPictureModesAsync(HarnessContext ctx)
    {
        async Task<Func<double, double, (int R, int G, int B, int A)>> PixelsAsync(string id)
        {
            var view = Identified(ctx, id)!;
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(view);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            var (width, height, scale) = (bitmap.PixelWidth, bitmap.PixelHeight, view.XamlRoot.RasterizationScale);
            return (x, y) =>
            {
                var at = (Math.Min((int)(y * scale), height - 1) * width + Math.Min((int)(x * scale), width - 1)) * 4;
                return at < 0 || at + 3 >= pixels.Length ? default : (pixels[at + 2], pixels[at + 1], pixels[at], pixels[at + 3]);
            };
        }
        async Task ExpectPartsAsync(string id, int across, int down, Func<int, int> column, Func<int, int> row)
        {
            var at = await PixelsAsync(id);
            var columns = Enumerable.Range(0, across).Select(x => (at(x + 0.5, down / 2 + 0.5).G + 10) / 20).ToList();
            var rows = Enumerable.Range(0, down).Select(y => (at(across / 2 + 0.5, y + 0.5).R + 10) / 20).ToList();
            ctx.Expect(columns.SequenceEqual(Enumerable.Range(0, across).Select(column)), $"drawing.resized-images: columns of '{id}': {string.Join(" ", columns)}");
            ctx.Expect(rows.SequenceEqual(Enumerable.Range(0, down).Select(row)), $"drawing.resized-images: rows of '{id}': {string.Join(" ", rows)}");
        }
        async Task ExpectTintAsync(string id, Windows.UI.Color color, double clearAt = 15)
        {
            var at = await PixelsAsync(id);
            var (full, clear) = (at(5, 10), at(clearAt, 10));
            var part = color.A / 255.0; // what is read is premultiplied
            ctx.Expect(Math.Abs(full.R - color.R * part) < 4 && Math.Abs(full.G - color.G * part) < 4 && Math.Abs(full.B - color.B * part) < 4 && Math.Abs(full.A - color.A) < 4,
                $"styles.template-image: '{id}' should be {color}, not {full}");
            ctx.Expect(clear.A == 0, $"styles.template-image: '{id}' should keep its shape ({clear})");
        }
        Windows.UI.Color Around(string id)
        {
            for (var at = VisualTreeHelper.GetParent(Identified(ctx, id)!); at is not null; at = VisualTreeHelper.GetParent(at))
                if (at is ContentPresenter { Foreground: SolidColorBrush brush }) return brush.Color;
            return default;
        }
        var (red, green) = (Windows.UI.Color.FromArgb(255, 255, 0, 0), Windows.UI.Color.FromArgb(255, 0, 255, 0));
        Func<int, int> bothAcross = x => x < 3 ? x : x < 25 ? 3 + (x - 3) % 4 : x - 18, bothDown = y => y < 2 ? y : y < 16 ? 2 + (y - 2) % 6 : y - 8;

        await Task.Delay(500); // pictures are decoded in the background
        await ExpectPartsAsync("tile", 30, 20, x => x % 12, y => y % 12);
        await ExpectPartsAsync("both", 30, 20, bothAcross, bothDown);
        await ExpectPartsAsync("changing", 30, 20, x => x < 3 ? x : x < 25 ? 3 + (x - 3) % 4 : x - 18, bothDown);
        await ExpectPartsAsync("paint", 30, 20, x => x / 2 % 12, y => y / 2);
        await ExpectPartsAsync("sharp", 36, 36, x => x / 3, y => y / 3);
        foreach (var (id, width, height) in new[] { ("fitted", 36, 36), ("filled", 60, 60), ("ratio", 60, 30) })
        {
            // From one side to the other all of the picture is there, or it is cropped evenly.
            var at = await PixelsAsync(id);
            var (wide, high) = (Math.Min(width, 60), Math.Min(height, 36));
            var steps = (at(wide - 1, high / 2).G - at(1, high / 2).G, at(wide / 2, high - 1).R - at(wide / 2, 1).R);
            var expected = (220, 220 * high / height);
            ctx.Expect(Math.Abs(steps.Item1 - expected.Item1) < 30 && Math.Abs(steps.Item2 - expected.Item2) < 30,
                $"styles.image-mode: '{id}' should be {width} by {height} ({steps}, not {expected})");
        }
        var caps = await PixelsAsync("caps");
        ctx.Expect(Enumerable.Range(0, 30).Where(x => x is < 3 or >= 25).All(x => (caps(x + 0.5, 10).G + 10) / 20 == (x < 3 ? x : x - 18)), "drawing.resized-images: caps should keep their size");
        await ExpectTintAsync("colored", red);
        await ExpectTintAsync("tiledTemplate", red);
        await ExpectTintAsync("inButton", Around("inButton"));
        ctx.Expect(Around("inButton") != Around("plain"), "styles.template-image: a prominent button should have another color");
        var plain = (await PixelsAsync("plain"))(5, 10);
        var isDark = Identified(ctx, "plain")!.ActualTheme == ElementTheme.Dark;
        ctx.Expect(plain.A > 200 && (isDark ? plain.R > 200 : plain.R < 60) && plain.R == plain.B, $"styles.template-image: without a color of its own it should be text's, not {plain}");
        var vector = (await PixelsAsync("vector"))(20, 20);
        ctx.Expect(vector is { R: > 250, G: < 5, B: < 5 }, $"styles.template-image: an SVG file too ({vector})");
        await ctx.CaptureAsync("first");

        // drawing.image-frames: the next image of an animation goes into the bitmap of the last one, without being decoded.
        var frame = Identified(ctx, "frame") as Microsoft.UI.Xaml.Controls.Image;
        var bitmapOfFrame = frame?.Source;
        ctx.Expect(bitmapOfFrame is not null && (await PixelsAsync("frame"))(10, 10) == (255, 0, 0, 255), "drawing.image-frames: the first image should be red");
        await ctx.InvokeButtonAsync("Change");
        await Task.Delay(500);
        var next = (await PixelsAsync("frame"))(10, 10);
        ctx.Expect(next == (0, 0, 255, 255) && ReferenceEquals(frame?.Source, bitmapOfFrame), $"drawing.image-frames: the next one should be blue, in the same bitmap ({next}, {frame?.Source?.GetType().Name})");
        await ExpectTintAsync("colored", green);
        var original = (await PixelsAsync("plain"))(5, 10);
        ctx.Expect(original == (0, 0, 255, 255), $"styles.template-image: and in its own colors with .original, not {original}");
        var changed = await PixelsAsync("changing");
        ctx.Expect(Math.Abs(changed(15, 10).G - 120) < 12 && changed(1, 10).G < 10 && changed(29, 10).G > 210, $"drawing.resized-images: without tiles it should stretch ({changed(1, 10)}, {changed(15, 10)}, {changed(29, 10)})");
        await ExpectTintAsync("inDisabled", Around("inDisabled"));
        // White either way in the light theme.
        ctx.Expect(!isDark || Around("inDisabled") != Around("inButton"), "styles.template-image: a button that is off should have another color");
        await ctx.CaptureAsync("changed");
        await ctx.InvokeButtonAsync("Change");
        await Task.Delay(500);
        await ExpectPartsAsync("changing", 30, 20, bothAcross, bothDown);
        // One as large as a window takes too long to draw for each size of a drag.
        var large = new TepDrawnPicture { Width = 3000, Height = 2000, HorizontalAlignment = HorizontalAlignment.Left, VerticalAlignment = VerticalAlignment.Top };
        var numbered = new TepPixels(Enumerable.Range(0, 1024 * 1024).SelectMany(i => new byte[] { 0, (byte)(i % 1024 / 5), 0, 255 }).ToArray(), 1024, 1024);
        large.Set(new(IsTiled: true));
        large.Show(numbered);
        var popup = new Popup { Child = large, XamlRoot = ctx.Root.XamlRoot, IsOpen = true };
        await Task.Delay(100);
        large.UpdateLayout();
        var isStretched = 0;
        for (var width = 2990; width > 2900; width -= 10)
        {
            large.Width = width;
            large.UpdateLayout();
            if (large.IsStretched) isStretched++;
            await Task.Delay(10);
        }
        ctx.Expect(isStretched > 0, "drawing.resized-images: a drag should stretch a large picture that is slow to draw");
        for (var wait = 0; wait < 20 && large.IsStretched; wait++) await Task.Delay(50);
        ctx.Expect(!large.IsStretched, "drawing.resized-images: and draw it once the size rests");
        popup.IsOpen = false;
        await ExpectTintAsync("plain", Windows.UI.Color.FromArgb((byte)plain.A, (byte)Math.Round(plain.R * 255.0 / plain.A), (byte)Math.Round(plain.G * 255.0 / plain.A), (byte)Math.Round(plain.B * 255.0 / plain.A)));
    }

    /// <summary>interactiveDismissDisabled: a real Escape doesn't close the sheet or popover until the app lets go.</summary>
    private static async Task CheckHeldSheetsAsync(HarnessContext ctx)
    {
        bool Shows(string text) => ctx.AllIncludingPopups().OfType<TextBlock>().Any(t => t.Text == text);
        async Task EscapeAsync()
        {
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
            await Task.Delay(500);
        }
        foreach (var kind in new[] { "sheet", "popover" })
        {
            await ctx.InvokeButtonAsync($"Open held {kind}");
            await Task.Delay(500);
            ctx.Expect(Shows($"Held {kind}"), $"present.held: the {kind} should open");
            await EscapeAsync();
            await EscapeAsync();
            ctx.Expect(Shows($"Held {kind}"), $"present.held: Escape should not close a held {kind}");
            if (!Shows($"Held {kind}")) continue;
            await ctx.InvokePopupButtonAsync("Let go");
            await Task.Delay(300);
            await EscapeAsync();
            ctx.Expect(!Shows($"Held {kind}"), $"present.held: Escape should close the {kind} once the app lets go");
        }
        ctx.Expect(Shows("Dismissed 1"), "present.held: onDismiss should have run once");
        // The app itself always can.
        await ctx.InvokeButtonAsync("Open held sheet");
        await Task.Delay(500);
        await ctx.InvokePopupButtonAsync("Close it");
        await Task.Delay(600);
        ctx.Expect(!Shows("Held sheet") && Shows("Dismissed 2"), "present.held: the app should be able to close a held sheet");

        // present.sheet-question: Escape asks first, and only the answer closes the sheet.
        await ctx.InvokeButtonAsync("Open asking sheet");
        await Task.Delay(500);
        foreach (var (answer, closes) in new[] { ("Keep editing", false), ("Discard", true) })
        {
            await EscapeAsync();
            ctx.Expect(Shows("Asking sheet"), $"present.sheet-question: Escape should not close the sheet before the answer {answer}");
            await ctx.InvokePopupButtonAsync(answer);
            await Task.Delay(600);
            ctx.Expect(Shows("Asking sheet") != closes, $"present.sheet-question: {answer} should {(closes ? "close" : "keep")} the sheet");
        }
        ctx.Expect(Shows("Dismissed 3"), "present.sheet-question: onDismiss should have run once more");
        if (ctx.OpenDialog() is { } left) left.Hide();
    }

    /// <summary>Every kind of control in a frame with more room than it needs (layout.flexible.framed-controls).</summary>
    private static async Task CheckFramedControlsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("rooms");
        string[][] rows =
        [
            ["button", "prominent", "plain", "toggle"], ["menu", "segmented", "stepper", "date"],
            ["field", "slider", "spinner", "bar"], ["link", "actions", "color", "gauge"],
        ];
        // The rows that fill share what the last one, 80 high, leaves; so do the rooms in a row.
        var width = (ctx.BoundsOf(ctx.Root).Width - 3 * 4) / 4;
        var height = (ctx.BoundsOf(ctx.Root).Height - 80 - 4 * 4) / 4;
        for (var row = 0; row < rows.Length; row++)
            for (var column = 0; column < 4; column++)
            {
                var id = rows[row][column];
                if (Identified(ctx, "room." + id) is not { } control) { ctx.Expect(false, $"framed-controls: no '{id}'"); continue; }
                var at = ctx.BoundsOf(control);
                var (x, y) = (column * (width + 4) + width / 2, row * (height + 4) + height / 2);
                ctx.Expect(Math.Abs(at.Left + at.Width / 2 - x) <= 2 && Math.Abs(at.Top + at.Height / 2 - y) <= 2,
                    $"framed-controls: '{id}' should stand in the middle of its room, at {x:F0}, {y:F0} ({control.GetType().Name} {at})");
                ctx.Expect(at.Height is > 0 and < 66, $"framed-controls: '{id}' should keep its height ({at})");
                if (id is "button" or "prominent" or "plain" or "toggle" or "menu" or "link" or "actions" or "color" or "spinner")
                    ctx.Expect(at.Width < width * 0.8, $"framed-controls: '{id}' should keep its width ({at} in {width:F0})");
            }
        if (Identified(ctx, "room.corner") is { } corner && Identified(ctx, "room.tall") is { } tall && Identified(ctx, "room.wide") is { } wide)
        {
            var (c, t, w) = (ctx.BoundsOf(corner), ctx.BoundsOf(tall), ctx.BoundsOf(wide));
            var bottom = ctx.BoundsOf(ctx.Root).Height;
            ctx.Expect(Math.Abs(c.Right - 200) <= 2 && Math.Abs(c.Bottom - bottom) <= 2 && c.Width < 120, $"framed-controls: the frame's alignment should place it in the corner ({c})");
            ctx.Expect(Math.Abs(t.Top + t.Height / 2 - (bottom - 40)) <= 2 && t.Height < 50, $"framed-controls: in the middle of a frame that is only higher ({t})");
            ctx.Expect(w.Width > width * 2, $"framed-controls: a label that fills makes the button fill ({w})");
        }
        else ctx.Expect(false, "framed-controls: the last row is missing");
    }

    /// <summary>TurnsDemoView: rotation3DEffect.</summary>
    private static async Task CheckTurnsAsync(HarnessContext ctx)
    {
        // How much of each line is red: across the middle, and down close to the left and right end of that.
        async Task<(double Left, double Right, double Top, double Bottom, double AtLeft, double AtRight, double AtTop, double AtBottom)> SeenAsync(string id)
        {
            var view = Identified(ctx, id)!;
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(view);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            var (width, height, scale) = (bitmap.PixelWidth, bitmap.PixelHeight, view.XamlRoot.RasterizationScale);
            bool IsRed(int x, int y) => pixels[(y * width + x) * 4 + 2] > 200 && pixels[(y * width + x) * 4 + 1] < 60 && pixels[(y * width + x) * 4] < 60;
            var across = Enumerable.Range(0, width).Where(x => IsRed(x, height / 2)).ToList();
            var down = Enumerable.Range(0, height).Where(y => IsRed(width / 2, y)).ToList();
            if (across.Count == 0) return default;
            double Down(int x) => Enumerable.Range(0, height).Count(y => IsRed(x, y)) / scale;
            double Across(int y) => Enumerable.Range(0, width).Count(x => IsRed(x, y)) / scale;
            var inset = across.Count / 10;
            var (top, bottom) = down.Count == 0 ? (0, 0) : (down[0], down[^1]);
            return (across[0] / scale, across[^1] / scale, top / scale, bottom / scale, Down(across[0] + inset), Down(across[^1] - inset),
                Across(top + down.Count / 10), Across(bottom - down.Count / 10));
        }
        await Task.Delay(300);
        var flat = await SeenAsync("flat");
        ctx.Expect(flat.Left < 1.5 && Math.Abs(flat.Right - 100) < 1.5 && Math.Abs(flat.AtLeft - 100) < 1.5, $"drawing.turns: without an angle nothing changes ({flat})");
        var sideways = await SeenAsync("sideways");
        ctx.Expect(sideways.Right - sideways.Left is > 42 and < 58, $"drawing.turns: turned by 60 degrees, a view should look half as wide ({sideways})");
        ctx.Expect(sideways.AtLeft > sideways.AtRight + 2, $"drawing.turns: around y its right side should go back ({sideways})");
        var back = await SeenAsync("back");
        ctx.Expect(back.Bottom - back.Top is > 42 and < 58, $"drawing.turns: and half as high around x ({back})");
        ctx.Expect(back.AtBottom > back.AtTop + 2, $"drawing.turns: around x its top should go back ({back})");
        var door = await SeenAsync("door");
        ctx.Expect(door.Left < 2 && door.Right is > 42 and < 58, $"drawing.turns: with an anchor that side should stay ({door})");
        await ctx.CaptureAsync("turns");

        await ctx.InvokeButtonAsync("Turn");
        var widths = new List<double>();
        for (var clock = Stopwatch.StartNew(); clock.ElapsedMilliseconds < 900; await Task.Delay(40))
        {
            var seen = await SeenAsync("turning");
            widths.Add(seen.Right - seen.Left);
        }
        ctx.Expect(widths.Any(w => w is > 15 and < 90), $"drawing.turns: an animation should pass through the angles between ({string.Join(" ", widths.Select(w => w.ToString("0")))})");
        ctx.Expect(widths[^1] < 3, $"drawing.turns: and end edge on ({widths[^1]:0})");
        await ctx.InvokeButtonAsync("Pressed 0");
        ctx.ExpectText("Pressed 1");

        using var mouse = ctx.TakeMouse();
        if (mouse is null) return;
        // Beside what is seen of a turned view, though it would be there without the turn, and then on it.
        var button = ctx.Find<Button>(b => VisualTreeDump.Walk(b).OfType<TextBlock>().Any(t => t.Text == "Pressed 1"))!;
        var turned = ctx.BoundsOf(button);
        ctx.Expect(turned.Width < button.ActualWidth * 0.85, $"drawing.turns: a turned button should be narrower ({turned.Width} of {button.ActualWidth})");
        foreach (var x in new[] { turned.X - 4, turned.X + 5 })
        {
            await mouse.MoveAsync(new(x, turned.Y + turned.Height / 2));
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
            await Task.Delay(200);
            if (x < turned.X) ctx.Expect(ctx.TextBlockWith("Pressed 1") is not null, "drawing.turns: a click beside a turned button should not press it");
        }
        await ctx.ExpectSoonAsync("Pressed 2", "drawing.turns: a click on a turned button should press it");
    }

    /// <summary>LoneExtraDemoApp: an app whose only menu is an extra's has no menu bar, and the window's content stays as the extra comes and goes.</summary>
    private static async Task CheckLoneExtraAsync(HarnessContext ctx)
    {
        MenuBar? Bar() => ctx.Find<MenuBar>(b => b.Visibility == Visibility.Visible && b.ActualHeight > 0);
        double Top() => ctx.BoundsOf(ctx.All().OfType<TextBlock>().First(t => t.Text.StartsWith("Poured", StringComparison.Ordinal))).Y;
        var field = ctx.Find<TextBox>(_ => true)!;
        async Task SwitchAsync()
        {
            var toggle = ctx.All().OfType<ToggleSwitch>().First();
            ((IToggleProvider)FrameworkElementAutomationPeer.CreatePeerForElement(toggle).GetPattern(PatternInterface.Toggle)).Toggle();
            await Task.Delay(300);
        }
        void ExpectContent(string when)
        {
            ctx.Expect(ReferenceEquals(ctx.Find<TextBox>(_ => true), field) && field.Text == "Ada", $"commands.menu-extra: {when}, the field should keep its text ('{ctx.Find<TextBox>(_ => true)?.Text}')");
            ctx.ExpectText("Count 1");
        }
        var top = Top();
        ctx.Expect(Bar() is null && TepTrayIcon.Shown.Any(i => i.Title == "Kettle"), $"commands.menu-extra: the extra should be an icon, and the window without a menu bar (bar {Bar()?.Items.FirstOrDefault()?.Title}, icons {string.Join(", ", TepTrayIcon.Shown.Select(i => i.Title))})");
        field.Text = "Ada";
        await ctx.InvokeButtonAsync("Count 0");
        await ctx.CaptureAsync("with");
        await SwitchAsync();
        ctx.Expect(Bar() is null && TepTrayIcon.Shown.Count == 0 && Math.Abs(Top() - top) < 1, $"commands.menu-extra: without the extra its icon should go and the content stay in place ({Top()}, {top} with it)");
        ExpectContent("without the extra");
        await ctx.CaptureAsync("without");
        await SwitchAsync();
        ctx.Expect(TepTrayIcon.Shown.Count == 1 && Math.Abs(Top() - top) < 1, $"commands.menu-extra: with the extra its icon should be back ({Top()}, {top} before)");
        ExpectContent("with the extra again");
        var pour = TepTrayIcon.Shown.FirstOrDefault()?.Rows().FirstOrDefault(r => r.Title == "Pour");
        ctx.Expect(pour is not null, "commands.menu-extra: the extra that is back should have its button");
        pour?.Choose?.Invoke();
        await ctx.ExpectSoonAsync("Poured 1", "commands.menu-extra: the button of an extra that is back should act");
    }

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_window_background_session();

    /// <summary>WindowBackgroundDemoApp: the window moves with its background, and not with a button.</summary>
    private static async Task CheckWindowBackgroundAsync(HarnessContext ctx)
    {
        using var mouse = ctx.TakeMouse();
        if (mouse is null)
        {
            ctx.Expect(false, "scenes.window-background: the harness window is not in the foreground, so the mouse was not used");
            return;
        }
        var window = ctx.Window.AppWindow;
        string? Report() => (ctx.Window as TepWinUIWindow)?.MoveReport;
        async Task DragByAsync(Windows.Foundation.Point start, Func<Task>? atEnd = null)
        {
            var was = window.Position;
            await mouse.MoveAsync(start);
            await mouse.LeftAsync(down: true);
            for (var i = 1; i <= 4; i++)
            {
                // The point is one of the window, which moves along.
                var scale = ctx.Window.Content.XamlRoot.RasterizationScale;
                await mouse.MoveAsync(new(start.X + 8 * i - (window.Position.X - was.X) / scale, start.Y + 8 * i - (window.Position.Y - was.Y) / scale));
            }
            await Task.Delay(100);
            if (atEnd is not null) await atEnd();
            await mouse.LeftAsync(down: false);
            await Task.Delay(200);
        }
        var button = ctx.BoundsOfText("Press")!.Value;
        var background = new Windows.Foundation.Point(button.Left + button.Width / 2, button.Bottom + 80);
        var from = window.Position;
        await DragByAsync(background);
        ctx.Expect(window.Position.X > from.X + 10 && window.Position.Y > from.Y + 10, $"scenes.window-background: the window should move with its background ({Report()})");

        from = window.Position;
        await DragByAsync(new(button.Left + button.Width / 2, button.Top + button.Height / 2));
        ctx.Expect(window.Position == from, $"scenes.window-background: a button doesn't move the window ({Report()})");

        await DragByAsync(background, async () =>
        {
            ctx.Expect(window.Position != from, $"scenes.window-background: it should have moved before Escape ({Report()})");
            await ctx.HoldKeyAsync(Windows.System.VirtualKey.Escape, () => Task.Delay(150));
            ctx.Expect(window.Position == from, $"scenes.window-background: Escape should put the window back ({Report()})");
        });
        ctx.Expect(window.Position == from, $"scenes.window-background: after Escape it stays ({Report()})");
    }

    /// <summary>FieldFontsDemoView: text fields and editors with a font of their own, or of a view around them.</summary>
    private static async Task CheckFieldFontsAsync(HarnessContext ctx)
    {
        // controls.field-alignment: .multilineTextAlignment says where the text of a field is.
        TextAlignment? Lies(string id) => Identified(ctx, id) switch { TextBox box => box.TextAlignment, RichEditBox rich => rich.TextAlignment, _ => null };
        ctx.Expect(Lies("aligned") == TextAlignment.Right && Lies("usual") is not (null or TextAlignment.Right),
            $"controls.field-alignment: the text should be at the right in one field and not in the other ({Lies("aligned")}, {Lies("usual")})");
        string FontOf(string id) => Identified(ctx, id) is Control field
            ? $"{field.FontSize} {field.FontWeight.Weight} {field.FontStyle} {field.FontFamily.Source.Split(',')[0]}" : "missing";
        void Has(string id, string font) => ctx.Expect(FontOf(id) == font, $"controls.field-font: '{id}' should have {font}, not {FontOf(id)}");
        // The field in the box is what shows the text.
        void SearchHas(string font)
        {
            var field = ctx.Find<AutoSuggestBox>(_ => true) is { } box ? VisualTreeDump.Walk(box).OfType<TextBox>().FirstOrDefault() : null;
            var its = field is null ? "missing" : $"{field.FontSize} {field.FontWeight.Weight} {field.FontStyle} {field.FontFamily.Source.Split(',')[0]}";
            ctx.Expect(its == font, $"controls.search-font: the search field should have {font}, not {its}");
        }
        void PartsHaveTheirFonts()
        {
            if (Identified(ctx, "styled") is not RichEditBox { Document: var document }) return;
            document.GetRange(21, 25).GetRect(Microsoft.UI.Text.PointOptions.ClientCoordinates, out var blocks, out _);
            var (serif, own) = (document.GetRange(15, 20).CharacterFormat, document.GetRange(21, 25).CharacterFormat);
            ctx.Expect(serif.Name == "Georgia" && serif.Size == 15 && Math.Abs(blocks.Width - 80) < 2,
                $"controls.field-font: parts of an editor in a font of the PC and in the app's own ({serif.Name} {serif.Size}, {own.Name} {blocks.Width})");
        }
        var usual = FontOf("usual"); // which font that is depends on the PC
        async Task CheckAsync()
        {
            Has("title", "24 600 Normal Segoe UI Variable");
            Has("code", "14 400 Normal Cascadia Mono");
            Has("secret", "24 600 Normal Segoe UI Variable");
            foreach (var id in new[] { "inside", "editor", "styled" }) Has(id, "20 600 Italic Segoe UI Variable");
            SearchHas("20 600 Italic Segoe UI Variable");
            Has("row", "20 600 Italic Segoe UI Variable");
            // What is drawn: the letters of the app's own font are as wide as they are high.
            if (Identified(ctx, "blocks") is TextBox blocks)
                ctx.Expect(Math.Abs(blocks.GetRectFromCharacterIndex(3, true).X - blocks.GetRectFromCharacterIndex(0, false).X - 80) < 2,
                    $"controls.field-font: the app's own font in a field ({blocks.GetRectFromCharacterIndex(3, true).X - blocks.GetRectFromCharacterIndex(0, false).X})");
            PartsHaveTheirFonts();
            if (Identified(ctx, "styled") is RichEditBox { Document: var document })
            {
                var (plain, bold) = (document.GetRange(0, 5).CharacterFormat, document.GetRange(10, 14).CharacterFormat);
                ctx.Expect(plain.Size == 15 && bold.Size == 15 && plain.Weight == 600 && bold.Weight >= 700 && plain.Italic == Microsoft.UI.Text.FormatEffect.On,
                    $"controls.field-font: the styled parts of an editor ({plain.Size} {plain.Weight} {plain.Italic}, {bold.Size} {bold.Weight})");
            }
            ctx.Expect(ctx.BoundsOf(Identified(ctx, "title")!).Height > ctx.BoundsOf(Identified(ctx, "usual")!).Height + 5, "controls.field-font: a field should be as high as its font needs");
            await Task.CompletedTask;
        }
        await CheckAsync();
        await ctx.CaptureAsync("fonts");
        await ctx.InvokeButtonAsync("Switch fonts");
        await Task.Delay(200);
        foreach (var id in new[] { "title", "code", "secret", "inside", "editor", "styled", "blocks", "row" }) Has(id, usual);
        SearchHas(usual);
        if (Identified(ctx, "styled") is RichEditBox box)
            ctx.Expect(box.Document.GetRange(0, 5).CharacterFormat is { Size: 10.5f, Weight: 400 }, $"controls.field-font: the parts without it ({box.Document.GetRange(0, 5).CharacterFormat.Size})");
        PartsHaveTheirFonts();
        await ctx.CaptureAsync("usual");
        await ctx.InvokeButtonAsync("Switch fonts");
        await Task.Delay(200);
        await CheckAsync();
    }

    /// <summary>FontsDemoView: a font file of the app's, one of the PC, and one that there isn't.</summary>
    private static async Task CheckFontsAsync(HarnessContext ctx)
    {
        // theme.custom-font: each of its letters is as wide as the font is high.
        double Width(string text) => ctx.BoundsOfText(text)?.Width ?? 0;
        foreach (var text in new[] { "text", "bold", "press" })
            ctx.Expect(Math.Abs(Width(text) - 30 * text.Length) < 2, $"theme.custom-font: '{text}' should be in the app's own font ({Width(text)})");
        ctx.Expect(Width("parts") is > 122 and < 135, $"theme.custom-font: a part of a text should be in it, and the rest not ({Width("parts")})");
        ctx.Expect(ctx.TextBlockWith("Hamburg")?.FontFamily.Source.StartsWith("Georgia") == true && Math.Abs(Width("Hamburg") - MeasuredWidth("Hamburg", "Georgia")) < 1.5,
            $"theme.custom-font: a font of the PC by its name ({Width("Hamburg")})");
        ctx.Expect(Math.Abs(Width("Hamburg s") - MeasuredWidth("Hamburg s", "Segoe UI Variable, Segoe UI")) < 1.5, $"theme.custom-font: the usual one for a name that there isn't ({Width("Hamburg s")})");

        // theme.font-width: the narrow letters of a font that has them.
        double usual(string text) => MeasuredWidth(text, "Bahnschrift");
        ctx.Expect(Width("narrow") < usual("narrow") * 0.95 && Width("narrower") < usual("narrower") * 0.88, $"theme.font-width: narrow letters ({Width("narrow")} of {usual("narrow")}, {Width("narrower")} of {usual("narrower")})");
        // Two letters are a block of 60 by 30. A picture of a canvas is as large as what is drawn in it.
        var canvas = Identified(ctx, "drawn");
        ctx.Expect(canvas is not null, "theme.custom-font: no canvas");
        if (canvas is not null)
        {
            var target = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await target.RenderAsync(canvas);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await target.GetPixelsAsync());
            var ink = Enumerable.Range(0, pixels.Length / 4).Count(i => pixels[i * 4 + 3] > 200) / Math.Pow(ctx.Window.Content.XamlRoot.RasterizationScale, 2);
            ctx.Expect(Math.Abs(ink - 60 * 30) < 150, $"theme.custom-font: in a canvas ({ink})");
        }

        // theme.leading: a little more or less than the usual height of lines, which WinUI rounds.
        double Height(string first) => ctx.Find<TextBlock>(t => t.Text.StartsWith(first + "\n") || t.Text.StartsWith(first + "\r"))?.ActualHeight ?? 0;
        var (natural, loose, tight, spaced) = (Height("usual"), Height("loose"), Height("tight"), Height("spaced"));
        ctx.Expect(natural > 0 && loose - natural is > 1 and < 7 && natural - tight is > 1 and < 7 && Math.Abs(spaced - loose) < 0.1,
            $"theme.leading: two lines are {natural} high, loose {loose}, tight {tight} and with spacing {spaced}");
        ctx.Expect(ctx.TextBlockWith("Capitals") is { } capitals && Microsoft.UI.Xaml.Documents.Typography.GetCapitals(capitals) == FontCapitals.AllSmallCaps, "theme.small-caps: not asked for");

        // WinUI finds files in the app's folder only.
        var inside = System.IO.Path.Combine(AppContext.BaseDirectory, "My fonts", "50% #1.ttf");
        ctx.Expect(TepFonts.SourceOf($"{inside.Replace('\\', '/')}#Lora").StartsWith("ms-appx:///My%20fonts/50%25%20%231.ttf#Lora, "), $"theme.custom-font: the path of a file ({TepFonts.SourceOf($"{inside}#Lora")})");
        ctx.Expect(!TepFonts.SourceOf(@"C:\Elsewhere\Lora.ttf#Lora").Contains("Lora"), "theme.custom-font: a file elsewhere");
        await ctx.CaptureAsync("fonts");

        static double MeasuredWidth(string text, string font)
        {
            var block = new TextBlock { Text = text, FontSize = 30, FontFamily = new Microsoft.UI.Xaml.Media.FontFamily(font) };
            block.Measure(new(double.PositiveInfinity, double.PositiveInfinity));
            return block.DesiredSize.Width;
        }
    }

    /// <summary>GrowingFieldsDemoView: fields with several lines, and texts that keep room for some.</summary>
    private static async Task CheckGrowingFieldsAsync(HarnessContext ctx)
    {
        var (note, draft) = (Identified(ctx, "note") as TextBox, Identified(ctx, "draft") as TextBox);
        ctx.Expect(note is not null && draft is not null, "controls.growing-field: no text boxes");
        if (note is null || draft is null) return;
        double Height(string id) => ctx.BoundsOf(Identified(ctx, id)!).Height;
        double Scrolls(TextBox box) => VisualTreeDump.Walk(box).OfType<ScrollViewer>().First().ScrollableHeight;

        // styles.line-room: as high as that many lines of its own font, whatever it says.
        // A TextBlock doesn't tell its room, but the text under it stands below that.
        double Room(string name) => ctx.BoundsOfText($"under {name}") is { } under && ctx.BoundsOfText(name) is { } text ? under.Top - text.Top : 0;
        var (one, two, large) = (Room("One"), Room("Two\nlines"), Room("Large\ntwo"));
        ctx.Expect(Math.Abs(Room("Short") - two) < 1.5 && two > one + 12, $"styles.line-room: a short text should have the height of two lines ({one}, {Room("Short")}, {two})");
        ctx.Expect(Math.Abs(Room("Large") - large) < 1.5 && large > two + 16, $"styles.line-room: also in another font ({Room("Large")}, {large})");
        // Its two lines are in the middle of the frame, and it is the first of them.
        ctx.Expect(Math.Abs(Room("Framed") - (100 + two) / 2) < 2, $"styles.line-room: a frame should place the room as a whole ({Room("Framed")}, {two})");

        // controls.growing-field: from two lines to four, and it scrolls from there.
        var empty = Height("note");
        await ctx.InvokeButtonAsync("Write 2");
        await Task.Delay(150);
        ctx.Expect(Math.Abs(Height("note") - empty) < 1.5, $"controls.growing-field: two lines should fit in the least height ({empty}, {Height("note")})");
        await ctx.InvokeButtonAsync("Write 3");
        await Task.Delay(150);
        var three = Height("note");
        await ctx.InvokeButtonAsync("Write 4");
        await Task.Delay(150);
        var four = Height("note");
        ctx.Expect(three > empty + 12 && Math.Abs(four - three - (three - empty)) < 2, $"controls.growing-field: it should grow by a line each ({empty}, {three}, {four})");
        ctx.Expect(Scrolls(note) < 1, $"controls.growing-field: four lines should fit ({Scrolls(note)})");
        await ctx.CaptureAsync("four");
        // Also in a font that the PC doesn't have, where a box and a text would have lines of their own.
        var font = note.FontFamily;
        note.FontFamily = new Microsoft.UI.Xaml.Media.FontFamily("No Such Font");
        await ctx.InvokeButtonAsync("Write 3");
        await ctx.InvokeButtonAsync("Write 4");
        await Task.Delay(150);
        ctx.Expect(Math.Abs(Height("note") - four) < 1.5 && Scrolls(note) < 1, $"controls.growing-field: four lines should fit without the font ({four}, {Height("note")}, {Scrolls(note)})");
        note.FontFamily = font;
        await ctx.InvokeButtonAsync("Write 6");
        await Task.Delay(150);
        ctx.Expect(Math.Abs(Height("note") - four) < 1.5 && Scrolls(note) > 12, $"controls.growing-field: six lines should scroll ({Height("note")}, {Scrolls(note)})");
        ctx.Expect(Math.Abs(Height("draft") - 32) < 1.5, $"controls.growing-field: one line should be as high as other fields ({Height("draft")})");

        // Return begins a line where the app has no action for it.
        await ctx.InvokeButtonAsync("Write 2");
        note.Focus(FocusState.Programmatic);
        note.Select(note.Text.Length, 0);
        await Task.Delay(150);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Enter);
        await ctx.ExpectSoonAsync("Note 3", "controls.growing-field: Return should begin a line");

        // With one it submits, and Shift-Return begins a line.
        draft.Focus(FocusState.Programmatic);
        await Task.Delay(150);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.A);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Enter, withShift: true);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.B);
        await ctx.ExpectSoonAsync("Draft a|b, sent nothing", "controls.growing-field: Shift-Return should begin a line, and the text go on there");
        ctx.Expect(Height("draft") > 45, $"controls.growing-field: it should grow with it ({Height("draft")})");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Enter);
        await ctx.ExpectSoonAsync("Draft a|b, sent a|b", "controls.growing-field: Return should submit");
        await ctx.CaptureAsync("typed");
    }

    /// <summary>PathsDemoView: a NavigationPath, the focused view's values, a list's refresh and swipe actions, a NavigationView.</summary>
    private static async Task CheckPathsAsync(HarnessContext ctx)
    {
        Button? Back() => ctx.Find<Button>(b => AutomationProperties.GetName(b) == "Back" && b.Visibility == Visibility.Visible);

        // nav.path: what the app appends is pushed, Back takes it off, and an empty path is the root.
        await ctx.InvokeButtonAsync("Push two");
        await ctx.ExpectSoonAsync("String word", "nav.path: the last value should be on top");
        ctx.ExpectText("Depth 2");
        if (Back() is { } back) await ctx.InvokeAsync(back, "back button");
        await ctx.ExpectSoonAsync("Number 1", "nav.path: Back should show the value before");
        ctx.ExpectText("Depth 1");
        await ctx.InvokeButtonAsync("To the root");
        await ctx.ExpectSoonAsync("Depth 0", "nav.path: an empty path");
        await ctx.InvokeButtonAsync("Number seven");
        await ctx.ExpectSoonAsync("Number 7", "nav.path: a link should push its value");
        ctx.ExpectText("Depth 1");

        // stateflow.focused-value: the value of the field with the focus, which a button can change.
        async Task GoToAsync(string field)
        {
            ctx.Find<TextBox>(t => t.PlaceholderText == field)?.Focus(FocusState.Programmatic);
            await Task.Delay(200);
        }
        await GoToAsync("Upper");
        await ctx.ExpectSoonAsync("At Upper, count 0", "stateflow.focused-value: in the upper field");
        await ctx.InvokeButtonAsync("Count here");
        await ctx.ExpectSoonAsync("Upper 1", "stateflow.focused-binding: the upper count should change");
        await GoToAsync("Lower");
        await ctx.ExpectSoonAsync("At Lower, count 0", "stateflow.focused-value: in the lower field");
        ctx.ExpectText("Lower 0");

        // containers.refreshable: what a pull and F5 start.
        ctx.ExpectText("Refreshed 0, names Ada Ben Cleo");
        ctx.Find<RefreshContainer>(_ => true)?.RequestRefresh();
        await ctx.ExpectSoonAsync("Refreshed 1, names Ada Ben Cleo", "containers.refreshable: the app's action should run once");

        // containers.swipe-actions: with a mouse they are in the row's menu.
        FrameworkElementAutomationPeer.CreatePeerForElement(ctx.TextBlockWith("Ben")).ShowContextMenu(); // as a right click on it does
        await Task.Delay(400);
        await ctx.InvokePopupButtonAsync("Remove");
        await ctx.ExpectSoonAsync("Refreshed 1, names Ada Cleo", "containers.swipe-actions: the action should remove its row");

        // nav.view: the first view beside the second, where its links open.
        var (side, detail) = (ctx.BoundsOfText("Open tea"), ctx.BoundsOfText("Choose a drink"));
        ctx.Expect(side is not null && detail is not null && side.Value.Right < detail.Value.Left, $"nav.view: two columns ({side}, {detail})");
        await ctx.SelectNavigationItemAsync("Open tea");
        await ctx.ExpectSoonAsync("About tea", "nav.view: a link should open in the second column");
        ctx.Expect(!ctx.HasText("Choose a drink") && ctx.HasText("Open tea"), "nav.view: in place of what was there, and the first stays");
        await ctx.CaptureAsync("paths");
    }

    /// <summary>SettingsDemoApp: the Settings scene, @AppStorage in two windows, SidebarCommands.</summary>
    private static async Task CheckSettingsAsync(HarnessContext ctx)
    {
        // scenes.settings: they open, and what is chosen there is stored and shows in the first window too.
        await ctx.InvokeButtonAsync("Open the settings");
        await Task.Delay(700);
        var failures = new List<string>();
        var opened = TepWinUIApplication.OpenWindows.FirstOrDefault(w => !ReferenceEquals(w, ctx.Window));
        var page = opened is null ? ctx : new HarnessContext(opened.RootHost, failures, window: opened);
        async Task ChooseAsync(string units)
        {
            if (opened is null) await ctx.InvokePopupButtonAsync($"Use {units}");
            else await page.InvokeButtonAsync($"Use {units}");
            await ctx.ExpectSoonAsync($"Units {units}, stored {units}", "stateflow.app-storage: the value should be stored and show in both");
            ctx.Expect(opened is null ? ctx.PopupHasText($"Settings say {units}") : page.HasText($"Settings say {units}"), $"scenes.settings: the settings should say {units}");
        }
        await ChooseAsync("metric");
        await ChooseAsync("imperial");
        await ChooseAsync("metric");
        foreach (var failure in failures) ctx.Expect(false, failure);
        opened?.Close();
        ctx.OpenDialog()?.Hide();
        await Task.Delay(500);

        // commands.sidebar: SidebarCommands hides the sidebar and shows it again.
        var bar = ctx.Find<MenuBar>(_ => true);
        var item = bar?.Items.SelectMany(m => m.Items).OfType<MenuFlyoutItem>().FirstOrDefault(i => i.Text.Contains("Sidebar", StringComparison.Ordinal));
        ctx.Expect(item is not null, "commands.sidebar: no menu item for the sidebar");
        if (item is null) return;
        bool IsSideShown() => ctx.BoundsOfText("Side row") is { Width: > 0 } place && place.Right > 0 && ctx.TextBlockWith("Side row") is { } side && IsShown(side);
        ctx.Expect(IsSideShown(), "commands.sidebar: the sidebar should show at first");
        await ctx.InvokeAsync(item, "sidebar item");
        await Task.Delay(700);
        ctx.Expect(!IsSideShown(), "commands.sidebar: it should be hidden");
        await ctx.InvokeAsync(item, "sidebar item");
        await Task.Delay(700);
        ctx.Expect(IsSideShown(), "commands.sidebar: it should show again");
        await ctx.CaptureAsync("settings");
    }

    /// <summary>
    /// TepNavigationDemoView: a NavigationStack shows the shown screen's .navigationTitle,
    /// a back button only after a push, and role: .destructive in the critical color
    /// (strata-637.6, docs/conformance/navigation.md).
    /// </summary>
    private static async Task CheckNavigationAsync(HarnessContext ctx)
    {
        Button? Back() => ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Back");

        // nav.title: the root's title heads the stack, with no back button at the root.
        if (ctx.BoundsOfText("Inbox") is { } title && ctx.BoundsOfText("Inbox root") is { } body)
        {
            ctx.Expect(title.Bottom <= body.Top + 1, "nav.title: 'Inbox' should sit above the content");
            ctx.Expect(Math.Abs(title.Left - ctx.BoundsOf(ctx.Root).Left - 16) <= 2, $"nav.title: the root title should be inset 16 ({title.Left:F0})");
            ctx.Expect(ctx.TextBlockWith("Inbox")!.FontSize > ctx.TextBlockWith("Inbox root")!.FontSize,
                "nav.title: the title should be larger than body text");
        }
        else ctx.Expect(false, "nav.title: the title 'Inbox' is not shown");
        ctx.Expect(Back() is not { Visibility: Visibility.Visible }, "nav.back: no back button at the root");

        // nav.destructive: role: .destructive uses the critical (red) brush.
        var delete = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Delete all");
        var critical = (SolidColorBrush)Application.Current.Resources["SystemFillColorCriticalBrush"];
        ctx.Expect(delete?.Foreground is SolidColorBrush fg && fg.Color == critical.Color,
            "nav.destructive: 'Delete all' should be drawn in the critical color");
        ctx.Expect(delete?.Style != (Style)Application.Current.Resources["AccentButtonStyle"],
            "nav.destructive: a plain destructive button should not use the accent style");
        await ctx.CaptureAsync("root");

        // nav.push: pushing shows the destination's title and a back button; back returns.
        await ctx.InvokeButtonAsync("Open message");
        await Task.Delay(400);
        ctx.ExpectText("Message: Hello");
        ctx.Expect(ctx.HasText("Message") && !ctx.HasText("Inbox"), "nav.push: the title should change to 'Message'");
        var back = Back();
        ctx.Expect(back is { Visibility: Visibility.Visible }, "nav.back: a back button should appear after a push");
        if (back is not null) ctx.Expect(ctx.BoundsOf(back).Top - ctx.BoundsOf(ctx.Root).Top >= 7.5, $"nav.back: it should have room above it ({ctx.BoundsOf(back)})");
        await ctx.CaptureAsync("pushed");
        if (back is not null)
        {
            await ctx.InvokeAsync(back, "back button");
            await Task.Delay(400);
            ctx.ExpectText("Inbox root");
            ctx.ExpectText("Inbox");
        }
    }

    /// <summary>False when the element or an ancestor is collapsed (deliberately not laid out).</summary>
    private static bool IsShown(UIElement element)
    {
        for (DependencyObject? d = element; d is not null; d = VisualTreeHelper.GetParent(d))
        {
            if (d is UIElement { Visibility: Visibility.Collapsed }) return false;
        }
        return true;
    }

    /// <summary>
    /// TepThemeDemoView: hierarchical text, background levels, materials and the separator use
    /// the theme's own brushes, so they stay legible in Dark Mode (strata-637.15,
    /// docs/conformance/theme.md). Checks are relative to the window's actual theme.
    /// </summary>
    private static async Task CheckThemeAsync(HarnessContext ctx)
    {
        var dark = ctx.Root.ActualTheme == ElementTheme.Dark;
        static double Luma(Windows.UI.Color c) => (0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B) / 255.0;
        Windows.UI.Color? ColorOf(Brush? b) => b switch
        {
            SolidColorBrush s => s.Color,
            Microsoft.UI.Xaml.Media.AcrylicBrush a => a.TintColor,
            _ => null,
        };
        var resources = Application.Current.Resources;
        Brush Theme(string key) => (Brush)resources[key];

        // theme.text-on-accent: white on an app's accent, in both themes, unless the accent is too pale.
        // Each theme goes by its own accent. Only the shown one's: a lookup in the other ends in this one's brushes.
        var (strong, pale) = (Windows.UI.Color.FromArgb(255, 0x7A, 0x3F, 0xC8), Windows.UI.Color.FromArgb(255, 0xFF, 0xE0, 0x66));
        foreach (var isStrong in new[] { true, false })
        {
            var own = new ResourceDictionary();
            own.MergedDictionaries.Add(new XamlControlsResources());
            TepWinUIApplication.ApplyAccent(own, light: isStrong != dark ? strong : pale, dark: isStrong == dark ? strong : pale);
            var text = isStrong ? Microsoft.UI.Colors.White : Microsoft.UI.Colors.Black;
            foreach (var key in new[] { "AccentButtonForeground", "ToggleSwitchKnobFillOn", "CheckBoxCheckGlyphForegroundChecked" })
            {
                var brush = AllDictionaries(own)
                    .Select(d => d.ThemeDictionaries.TryGetValue(dark ? "Default" : "Light", out var t) && ((ResourceDictionary)t).TryGetValue(key, out var b) ? b as Brush : null)
                    .FirstOrDefault(b => b is not null);
                ctx.Expect(ColorOf(brush) == text, $"theme.text-on-accent: {key} on a {(isStrong ? "strong" : "pale")} accent should be {text}, not {ColorOf(brush)}");
            }
        }
        static IEnumerable<ResourceDictionary> AllDictionaries(ResourceDictionary d) => d.MergedDictionaries.SelectMany(AllDictionaries).Prepend(d);

        // theme.secondary-text: .secondary/.tertiary text use the theme's text brushes.
        var secondary = ctx.TextBlockWith("Secondary text");
        var tertiary = ctx.TextBlockWith("Tertiary text");
        ctx.Expect(ReferenceEquals(secondary?.Foreground, Theme("TextFillColorSecondaryBrush")),
            "theme.secondary-text: .secondary should use TextFillColorSecondaryBrush");
        ctx.Expect(ReferenceEquals(tertiary?.Foreground, Theme("TextFillColorTertiaryBrush")),
            "theme.secondary-text: .tertiary should use TextFillColorTertiaryBrush");
        if (ColorOf(secondary?.Foreground) is { } sc)
        {
            ctx.Expect(dark ? Luma(sc) > 0.5 : Luma(sc) < 0.5,
                $"theme.secondary-text: secondary text should contrast with the {(dark ? "dark" : "light")} background (luma {Luma(sc):F2})");
        }

        // theme.backgrounds / material / separator: fills come from theme brushes.
        var fills = ctx.TepElements().OfType<Border>().Where(b => b.Width == 160).ToList();
        ctx.Expect(fills.Count >= 4, $"theme.backgrounds: expected the four 160-wide swatches (found {fills.Count})");
        if (fills.Count >= 4)
        {
            ctx.Expect(ReferenceEquals(fills[0].Background, Theme("SolidBackgroundFillColorTertiaryBrush")),
                "theme.backgrounds: .background should use SolidBackgroundFillColorTertiaryBrush");
            ctx.Expect(ReferenceEquals(fills[1].Background, Theme("SolidBackgroundFillColorSecondaryBrush")),
                "theme.backgrounds: .background.secondary should use SolidBackgroundFillColorSecondaryBrush");
            ctx.Expect(ReferenceEquals(fills[2].Background, Theme("AcrylicInAppFillColorDefaultBrush")),
                "theme.material: .thinMaterial should use the in-app acrylic brush");
            ctx.Expect(ReferenceEquals(fills[3].Background, Theme("DividerStrokeColorDefaultBrush")),
                "theme.separator: .separator should use DividerStrokeColorDefaultBrush");
            if (ColorOf(fills[0].Background) is { } bg)
            {
                ctx.Expect(dark ? Luma(bg) < 0.3 : Luma(bg) > 0.7,
                    $"theme.backgrounds: .background should be {(dark ? "dark" : "light")} (luma {Luma(bg):F2})");
            }
        }
        // theme.named-colors: .blue and the like are the brighter system colors in Dark Mode.
        void NamedColors(bool isDark)
        {
            var text = ColorOf(ctx.TextBlockWith("Blue text")?.Foreground);
            var swatch = ColorOf(ctx.TepElements().OfType<Border>().FirstOrDefault(b => b.Width == 150)?.Background);
            var blue = isDark ? Windows.UI.Color.FromArgb(255, 10, 132, 255) : Windows.UI.Color.FromArgb(255, 26, 115, 242);
            var purple = isDark ? Windows.UI.Color.FromArgb(128, 191, 90, 242) : Windows.UI.Color.FromArgb(128, 153, 77, 217);
            ctx.Expect(text == blue, $"theme.named-colors: .blue text should be {blue} in {(isDark ? "dark" : "light")} (was {text})");
            ctx.Expect(swatch == purple, $"theme.named-colors: a .purple.opacity(0.5) fill should be {purple} in {(isDark ? "dark" : "light")} (was {swatch})");
        }
        NamedColors(dark);
        // theme.part: a part with a color scheme of its own keeps it, whatever the window has.
        void Cards(string when)
        {
            foreach (var (name, isDark) in new[] { ("Dark", true), ("Light", false) })
            {
                var theme = isDark ? ElementTheme.Dark : ElementTheme.Light;
                foreach (var words in new[] { $"{name} card", $"{name} details", $"{name} button" })
                {
                    var text = ctx.TextBlockWith(words);
                    var color = ColorOf(text?.Foreground);
                    ctx.Expect(text?.ActualTheme == theme && color is { } c && (isDark ? Luma(c) > 0.5 : Luma(c) < 0.5),
                        $"theme.part: '{words}' should be in the {theme} theme {when} (is {text?.ActualTheme}, {color})");
                }
            }
        }
        Cards("at first");
        await ctx.CaptureAsync("theme");

        // theme.switch (strata-637.18): flipping the window between light and dark re-resolves
        // every theme brush the host applied (text, fills, separator, Divider).
        var host = (FrameworkElement)VisualTreeHelper.GetParent(ctx.Root);
        Border? Divider() => ctx.TepElements().OfType<Border>().FirstOrDefault(b => b.Height == 1);
        double? LumaOf(Brush? b) => ColorOf(b) is { } c ? Luma(c) : null;
        var before = (text: LumaOf(secondary?.Foreground), bg: fills.Count >= 4 ? LumaOf(fills[0].Background) : null,
            sep: fills.Count >= 4 ? LumaOf(fills[3].Background) : null, divider: LumaOf(Divider()?.Background));
        host.RequestedTheme = dark ? ElementTheme.Light : ElementTheme.Dark;
        await Task.Delay(500);
        var nowDark = !dark;
        ctx.Expect(ctx.Root.ActualTheme == (nowDark ? ElementTheme.Dark : ElementTheme.Light), "theme.switch: the content should switch theme");
        NamedColors(nowDark);
        var flipped = ctx.TepElements().OfType<Border>().Where(b => b.Width == 160).ToList();
        var after = (text: LumaOf(ctx.TextBlockWith("Secondary text")?.Foreground),
            bg: flipped.Count >= 4 ? LumaOf(flipped[0].Background) : null,
            sep: flipped.Count >= 4 ? LumaOf(flipped[3].Background) : null, divider: LumaOf(Divider()?.Background));
        void Flipped(string what, double? was, double? now, bool lighterWhenDark)
        {
            var ok = was is { } w && now is { } n && (nowDark == lighterWhenDark ? n > w + 0.2 : n < w - 0.2);
            ctx.Expect(ok, $"theme.switch: {what} should follow the switch to {(nowDark ? "dark" : "light")} (luma {was:F2} -> {now:F2})");
        }
        Flipped("secondary text", before.text, after.text, lighterWhenDark: true);
        Flipped(".background", before.bg, after.bg, lighterWhenDark: false);
        ctx.Expect(after.sep is not null && after.sep != before.sep, $"theme.switch: .separator should change ({before.sep:F2} -> {after.sep:F2})");
        ctx.Expect(after.divider is not null && after.divider != before.divider, $"theme.switch: Divider should change ({before.divider:F2} -> {after.divider:F2})");
        Cards("in the other theme");
        // A sheet has the colors of the part that opens it.
        foreach (var (name, theme) in new[] { ("Dark", ElementTheme.Dark), ("Light", ElementTheme.Light) })
        {
            await ctx.InvokeButtonAsync($"{name} button");
            for (var wait = 0; wait < 30 && !ctx.PopupHasText($"{name} sheet"); wait++) await Task.Delay(50);
            await Task.Delay(300);
            var words = ctx.AllIncludingPopups().OfType<TextBlock>().FirstOrDefault(t => t.Text == $"{name} sheet");
            var color = ColorOf(words?.Foreground);
            ctx.Expect(words?.ActualTheme == theme && ctx.OpenDialog()?.ActualTheme == theme && color is { } c && (theme == ElementTheme.Dark ? Luma(c) > 0.5 : Luma(c) < 0.5),
                $"theme.part: the sheet of the {name} card should be {theme} with its text (is {ctx.OpenDialog()?.ActualTheme}, {words?.ActualTheme}, {color})");
            await ctx.CaptureAsync($"theme-sheet-{name.ToLowerInvariant()}");
            await ctx.InvokePopupButtonAsync($"Close {name}");
            await Task.Delay(500);
        }
        ctx.Expect(ctx.TextBlockWith("Primary text")?.ActualTheme == ctx.Root.ActualTheme, "theme.part: the text beside the cards should have the window's theme");
        await ctx.CaptureAsync("theme-switched");
        host.ClearValue(FrameworkElement.RequestedThemeProperty);
        await Task.Delay(300);
    }

    /// <summary>
    /// TepContentUnavailableDemoView: each ContentUnavailableView shows its symbol, title and
    /// description (or custom views) centered in its share of the window (strata-637.14,
    /// docs/conformance/content-unavailable.md).
    /// </summary>
    private static async Task CheckContentUnavailableAsync(HarnessContext ctx)
    {
        var root = ctx.BoundsOf(ctx.Root);
        double CenterX(Windows.Foundation.Rect r) => (r.Left + r.Right) / 2;

        // unavailable.standard: icon, title and description, centered, in that order.
        if (ctx.BoundsOfText("No Mail") is { } title && ctx.BoundsOfText("New messages appear here.") is { } desc)
        {
            ctx.Expect(Math.Abs(CenterX(title) - CenterX(root)) <= 4 && Math.Abs(CenterX(desc) - CenterX(root)) <= 4,
                $"unavailable.standard: title and description should be centered ({CenterX(title):F0}/{CenterX(desc):F0} vs {CenterX(root):F0})");
            ctx.Expect(desc.Top >= title.Bottom, "unavailable.standard: the description should be below the title");
            ctx.Expect(title.Top > 20, "unavailable.standard: content should be vertically centered in its area, not at the top");
            var icon = ctx.Find<FontIcon>(i => i.FontSize >= 40);
            ctx.Expect(icon?.FontFamily.Source.Contains("FluentSystemIcons-Regular") == true && icon.Glyph != "\uE946",
                $"unavailable.standard: 'tray' should draw from Fluent UI System Icons, got {icon?.FontFamily.Source} U+{(icon?.Glyph is { Length: > 0 } g ? ((int)g[0]).ToString("X4") : "none")}");
            ctx.Expect(icon is not null && ctx.BoundsOf(icon).Bottom <= title.Top + 1,
                "unavailable.standard: the symbol should be drawn above the title");
            ctx.Expect(ReferenceEquals(ctx.TextBlockWith("New messages appear here.")!.Foreground,
                    Application.Current.Resources["TextFillColorSecondaryBrush"]),
                "unavailable.standard: the description should use the secondary text color");
        }
        else ctx.Expect(false, "unavailable.standard: title or description missing");

        // unavailable.custom: label, description and actions views; the action runs.
        ctx.ExpectText("Offline");
        ctx.ExpectText("Retries: 0");
        var offline = ctx.BoundsOfText("Offline");
        var offlineIcon = ctx.TepElements().OfType<FontIcon>().FirstOrDefault(i => i.FontSize >= 40 && offline is { } o
            && ctx.BoundsOf(i).Bottom <= o.Top + 1 && o.Top - ctx.BoundsOf(i).Bottom < 40);
        ctx.Expect(offlineIcon is not null, "unavailable.custom: the label's symbol should be large and above its title");
        ctx.Expect(offlineIcon?.Foreground is SolidColorBrush { Color.A: < 255 },
            "unavailable.custom: the symbol should use the secondary text color");
        await ctx.InvokeButtonAsync("Retry");
        await Task.Delay(400);
        ctx.ExpectText("Retries: 1");

        // unavailable.search: the standard search view names the query.
        ctx.ExpectText("No Results for \u201Czzz\u201D");
        ctx.ExpectText("Check the spelling or try a new search.");
        await ctx.CaptureAsync("unavailable");
    }

    /// <summary>
    /// TepDecorationDemoView: .background/.cornerRadius paint behind text and stacks, and padding
    /// before .background is inside it, after it outside (strata-637.4, docs/conformance/decorations.md).
    /// </summary>
    private static async Task CheckDecorationsAsync(HarnessContext ctx)
    {
        const double tol = 1.5;
        Border? Behind(string text) => ctx.TextBlockWith(text) is { } t ? FindAncestor<Border>(t, b => b.Background is not null) : null;

        // decor.chip: Text.padding(10).background(...).cornerRadius(8): a rounded fill 10px beyond the text.
        if (Behind("Chip") is { } chip && ctx.BoundsOfText("Chip") is { } chipText)
        {
            var b = ctx.BoundsOf(chip);
            ctx.Expect(Math.Abs(chipText.Left - b.Left - 10) <= tol && Math.Abs(b.Bottom - chipText.Bottom - 10) <= tol,
                $"decor.chip: the fill should extend 10px around the text (left {chipText.Left - b.Left:F1}, bottom {b.Bottom - chipText.Bottom:F1})");
            ctx.Expect(chip.CornerRadius.TopLeft == 8, $"decor.chip: corners should be rounded 8 (were {chip.CornerRadius.TopLeft})");
        }
        else ctx.Expect(false, "decor.chip: no background behind 'Chip'");

        // decor.tight: Text.background(...).padding(10): the fill hugs the text; the padding is outside.
        if (Behind("Tight") is { } tight && ctx.BoundsOfText("Tight") is { } tightText)
        {
            var b = ctx.BoundsOf(tight);
            ctx.Expect(Math.Abs(tightText.Left - b.Left) <= tol && Math.Abs(b.Width - tightText.Width) <= tol + 1,
                $"decor.tight: the fill should hug the text ({b.Width:F1} vs {tightText.Width:F1})");
        }
        else ctx.Expect(false, "decor.tight: no background behind 'Tight'");

        // decor.card: a padded VStack with a background and rounded corners.
        if (ctx.TextBlockWith("Card title") is { } title && FindAncestor<Border>(title, p => p.Background is not null) is { } card)
        {
            var b = ctx.BoundsOf(card); var t = ctx.BoundsOfText("Card title")!.Value;
            ctx.Expect(Math.Abs(t.Left - b.Left - 12) <= tol && Math.Abs(t.Top - b.Top - 12) <= tol,
                $"decor.card: content should be inset 12px inside the fill ({t.Left - b.Left:F1}, {t.Top - b.Top:F1})");
            ctx.Expect(card.CornerRadius.TopLeft == 12, "decor.card: corners should be rounded 12");
            ctx.Expect(ctx.BoundsOfText("Card body") is { } body && body.Top > t.Bottom && body.Bottom <= b.Bottom,
                "decor.card: every child of the decorated stack ('Card body') should render inside the card");
        }
        else ctx.Expect(false, "decor.card: the card stack has no background");

        // decor.gradient-direction: LinearGradient runs from startPoint to endPoint; RadialGradient's
        // endRadius is in points.
        var borders = ctx.TepElements().OfType<Border>().ToList();
        var linear = borders.Select(b => b.Background).OfType<LinearGradientBrush>().ToList();
        static bool At(Windows.Foundation.Point p, double x, double y) => Math.Abs(p.X - x) < 0.01 && Math.Abs(p.Y - y) < 0.01;
        ctx.Expect(linear.Any(g => At(g.StartPoint, 0, 0.5) && At(g.EndPoint, 1, 0.5)),
            "decor.gradient-direction: a .leading → .trailing gradient should run left to right");
        ctx.Expect(linear.Any(g => At(g.StartPoint, 0.5, 0) && At(g.EndPoint, 0.5, 1)),
            "decor.gradient-direction: a .top → .bottom gradient should run top to bottom");
        ctx.Expect(borders.Select(b => b.Background).OfType<RadialGradientBrush>().Any(r => Math.Abs(r.RadiusX - 0.5) < 0.01 && At(r.Center, 0.5, 0.5)),
            "decor.gradient-direction: a 40pt RadialGradient with endRadius 20 should reach its edges");

        // decor.shadow: .shadow casts a drop shadow with the given blur, offset and color, shaped
        // like what the view draws.
        var shadows = ctx.TepElements().OfType<Canvas>()
            .Select(c => (canvas: c, visual: Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementChildVisual(c) as Microsoft.UI.Composition.SpriteVisual))
            .Where(s => s.visual is { IsVisible: true, Shadow: Microsoft.UI.Composition.DropShadow })
            .Select(s => (s.canvas, visual: s.visual!, shadow: (Microsoft.UI.Composition.DropShadow)s.visual!.Shadow)).ToList();
        ctx.Expect(shadows.Count == 4, $"decor.shadow: four views have .shadow (found {shadows.Count} shadows)");
        if (ctx.TextBlockWith("Raised") is { } raised && FindAncestor<Border>(raised, b => b.Background is not null) is { } raisedCard)
        {
            var host = VisualTreeHelper.GetParent(raisedCard) as Grid;
            var s = shadows.FirstOrDefault(x => ReferenceEquals(VisualTreeHelper.GetParent(x.canvas), host));
            ctx.Expect(s.shadow is { } sh && sh.BlurRadius == 12 && sh.Offset.Y == 4 && sh.Color.A is > 90 and < 115 && sh.Mask is not null,
                $"decor.shadow: the card's shadow should blur 12 (radius 6), drop 4pt, be 40% black and rounded (blur {s.shadow?.BlurRadius}, y {s.shadow?.Offset.Y}, alpha {s.shadow?.Color.A})");
            ctx.Expect(s.visual is { } v && Math.Abs(v.Size.X - raisedCard.ActualWidth) < 1 && Math.Abs(v.Size.Y - raisedCard.ActualHeight) < 1,
                "decor.shadow: the card's shadow should match the card's size");
            // A card of a set size, centered in a wide host that then narrows, moves without
            // resizing: its shadow should move with it.
            if (host is not null && s.visual is { } moved)
            {
                (raisedCard.Width, raisedCard.HorizontalAlignment) = (raisedCard.ActualWidth, HorizontalAlignment.Center);
                foreach (var hostWidth in new[] { raisedCard.ActualWidth + 200, raisedCard.ActualWidth + 40 })
                {
                    host.Width = hostWidth;
                    await Task.Delay(200);
                    var x = raisedCard.TransformToVisual(host).TransformPoint(new Windows.Foundation.Point(0, 0)).X;
                    ctx.Expect(Math.Abs(moved.Offset.X - x) < 1, $"decor.shadow: the shadow should be under the card at {x:F0} (it is at {moved.Offset.X:F0})");
                }
                host.ClearValue(FrameworkElement.WidthProperty);
                raisedCard.ClearValue(FrameworkElement.WidthProperty);
                raisedCard.HorizontalAlignment = HorizontalAlignment.Stretch;
                await Task.Delay(100);
            }
        }
        else ctx.Expect(false, "decor.shadow: the 'Raised' card has no background");
        if (ctx.TextBlockWith("Glow") is { } glow)
        {
            ctx.Expect(shadows.Any(x => x.shadow is { Mask: Microsoft.UI.Composition.CompositionBrush, Offset.X: 2 } && x.visual.Size.X == (float)glow.ActualWidth),
                "decor.shadow: the text's shadow follows the text, offset 2pt");
        }
        if (ctx.TepElements().OfType<FrameworkElement>().FirstOrDefault(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == "Pair") is { } pair)
        {
            // Two circles of 20pt, 20pt apart, with a shadow 5pt to the right.
            using var mouse = ctx.TakeMouse();
            if (mouse is null) { ctx.Expect(false, "decor.shadow: the harness window is not in the foreground, so its colors were not read"); return; }
            var end = pair.TransformToVisual(ctx.Root).TransformPoint(new Windows.Foundation.Point(pair.ActualWidth, pair.ActualHeight / 2));
            Task<Windows.UI.Color> ColorAt(double x) => mouse.ColorAtAsync(new Windows.Foundation.Point(end.X + x, end.Y));
            var (between, beside, around) = (await ColorAt(-30), await ColorAt(2.5), await ColorAt(12));
            ctx.Expect(beside.R > 180 && beside.G < 100, $"decor.shadow: a group's views should cast its shadow (#{beside.R:X2}{beside.G:X2}{beside.B:X2} beside the last one)");
            ctx.Expect(Math.Abs(between.R - around.R) < 8 && Math.Abs(between.G - around.G) < 8,
                $"decor.shadow: but not the space between them (#{between.R:X2}{between.G:X2}{between.B:X2} there, #{around.R:X2}{around.G:X2}{around.B:X2} around)");
        }
        else ctx.Expect(false, "decor.shadow: the pair of circles is missing");
        await ctx.CaptureAsync("decor");
    }

    /// <summary>
    /// TepSymbolGalleryDemoView: every mapped SF Symbol draws from the bundled Fluent UI System
    /// Icons fonts, never the placeholder; .fill symbols use the filled font (strata-637.22).
    /// </summary>
    private static async Task CheckSymbolsAsync(HarnessContext ctx)
    {
        var icons = ctx.TepElements().OfType<FontIcon>().Where(IsShown).ToList();
        ctx.Expect(icons.Count >= 20, $"symbols: expected a screenful of icons, found {icons.Count}");
        foreach (var icon in icons)
        {
            var family = icon.FontFamily.Source;
            ctx.Expect(family.Contains("FluentSystemIcons-") && icon.Glyph != "\uE946" && icon.ActualWidth > 0,
                $"symbols: an icon drew from '{family}' U+{(icon.Glyph is { Length: > 0 } g ? ((int)g[0]).ToString("X4") : "none")}");
        }
        await ctx.CaptureAsync("symbols");

        // Scroll to the end: the last realized icons (and .fill ones like star.fill) must also resolve.
        if (ctx.Find<ScrollViewer>(_ => true) is { } scroller)
        {
            scroller.ChangeView(null, scroller.ScrollableHeight, null, disableAnimation: true);
            await Task.Delay(500);
            var filled = ctx.TepElements().OfType<FontIcon>().Where(IsShown)
                .Count(i => i.FontFamily.Source.Contains("FluentSystemIcons-Filled"));
            ctx.Expect(ctx.TextBlockWith("xmark.circle") is not null, "symbols: scrolling should reach the last symbols");
            ctx.Expect(filled > 0, "symbols: .fill symbols near the end (star.fill) should draw from the filled font");
            await ctx.CaptureAsync("symbols-end");
        }
    }

    /// <summary>
    /// TepToolbarDemoView: .toolbar items in a bar above the content, placed by
    /// ToolbarItemPlacement; .bottomBar below it; .keyboard hidden (strata-637.20, docs/conformance/toolbar.md).
    /// </summary>
    private static async Task CheckToolbarAsync(HarnessContext ctx)
    {
        const double tol = 2;
        Windows.Foundation.Rect? At(string text) => ctx.BoundsOfText(text);
        if (At("Lead") is { } lead && At("Principal") is { } principal && At("Add") is { } add && At("Bare") is { } bare &&
            At("Message 0") is { } first && At("Inbox") is { } title)
        {
            // toolbar.bar: every top item is in one row, below the title and above the content.
            foreach (var (name, r) in new[] { ("Lead", lead), ("Principal", principal), ("Add", add), ("Bare", bare) })
            {
                ctx.Expect(r.Top >= title.Bottom - tol && r.Bottom <= first.Top + tol,
                    $"toolbar.bar: '{name}' should be between the title and the content");
            }
            // toolbar.placement: navigation leading, principal centered, actions trailing.
            ctx.Expect(lead.Left < principal.Left && principal.Right < add.Left && principal.Right < bare.Left,
                "toolbar.placement: order should be Lead | Principal | Add, Bare");
            var width = ctx.BoundsOf(ctx.TextBlockWith("Inbox")!.XamlRoot.Content as FrameworkElement ?? ctx.TextBlockWith("Inbox")!).Width;
            ctx.Expect(Math.Abs((principal.Left + principal.Right) / 2 - width / 2) <= 40,
                $"toolbar.placement: the principal item should be centered ({(principal.Left + principal.Right) / 2:F0} of {width:F0})");
            ctx.Expect(Math.Max(add.Right, bare.Right) >= width - 60, "toolbar.placement: actions should be at the trailing edge");
            // toolbar.margins: neither the title nor the items touch the column's edges.
            var column = ctx.BoundsOf(ctx.Root);
            Windows.Foundation.Rect ButtonAround(string text) => ctx.BoundsOf(FindAncestor<Button>(ctx.TextBlockWith(text)!, _ => true)!);
            var (first0, last0) = (ButtonAround("Lead").Left - column.Left, column.Right - Math.Max(ButtonAround("Add").Right, ButtonAround("Bare").Right));
            ctx.Expect(title.Left - column.Left >= 12 && first0 >= 11 && last0 >= 11,
                $"toolbar.margins: the title and items should be inset (title {title.Left - column.Left:F0}, leading {first0:F0}, trailing {last0:F0})");
        }
        else ctx.Expect(false, "toolbar.bar: an item, the title or the content is missing");

        // toolbar.bottom: the bottom bar group is below the content; toolbar.keyboard: not shown.
        if (At("Archive") is { } archive && At("Delete") is { } delete && At("Message 2") is { } last)
        {
            ctx.Expect(archive.Top >= last.Bottom && Math.Abs(archive.Top - delete.Top) <= tol,
                "toolbar.bottom: .bottomBar items should be in a row below the content");
        }
        else ctx.Expect(false, "toolbar.bottom: the bottom bar items are missing");
        ctx.Expect(!ctx.HasText("Done typing"), "toolbar.keyboard: a .keyboard item has no place on desktop");

        // toolbar.compact: with too little room, a button with an icon drops its text; none leave the window.
        if (ctx.TextBlockWith("Share report") is { } shareText && FindAncestor<Button>(shareText, _ => true) is { } share)
        {
            var wide = share.ActualWidth;
            ctx.Root.Width = 300;
            await Task.Delay(300);
            var spoken = Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(share)?.GetName();
            var (narrow, bare300) = (ctx.BoundsOf(share), ctx.BoundsOfText("Bare"));
            ctx.Expect(shareText.Visibility == Visibility.Collapsed && narrow.Width is > 24 and < 60, $"toolbar.compact: 'Share report' should shrink to its icon (width {narrow.Width:F0}, was {wide:F0})");
            ctx.Expect(bare300 is { } b && b.Right <= ctx.BoundsOf(ctx.Root).Left + 300 - 11, $"toolbar.compact: the last item should stay inside (ends {bare300?.Right:F0})");
            ctx.Expect(ToolTipService.GetToolTip(share) as string == "Share report" && spoken == "Share report",
                $"toolbar.compact: its text should be its tooltip and its name (tooltip '{ToolTipService.GetToolTip(share)}', name '{spoken}')");
            ctx.Root.ClearValue(FrameworkElement.WidthProperty);
            await Task.Delay(300);
            ctx.Expect(shareText.Visibility == Visibility.Visible && Math.Abs(share.ActualWidth - wide) < 1 && ToolTipService.GetToolTip(share) is null,
                $"toolbar.compact: the text should come back with the room (width {share.ActualWidth:F0}, was {wide:F0})");
        }
        else ctx.Expect(false, "toolbar.compact: the 'Share report' button is missing");

        // toolbar.content: the screen fills the column, so the bottom bar sits at the window's foot.
        var windowHeight = ctx.BoundsOf(ctx.Root).Bottom; // the content's: the window also has a title bar
        if (At("Archive") is { } bottomItem)
        {
            ctx.Expect(bottomItem.Bottom >= windowHeight - 40,
                $"toolbar.content: the bottom bar should be at the bottom of the window ({bottomItem.Bottom:F0} of {windowHeight:F0})");
        }
        await ctx.CaptureAsync("toolbar");
        await ctx.InvokeButtonAsync("Add");
        await Task.Delay(300);
        ctx.ExpectText("Message 3");
    }

    /// <summary>
    /// TepAccessibilityDemoView: .accessibilityValue is read after the name, and
    /// .accessibilityHidden removes a view and its contents from UI Automation's control and
    /// content views (strata-637.8, docs/conformance/accessibility.md).
    /// </summary>
    private static async Task CheckAccessibilityAsync(HarnessContext ctx)
    {
        static Microsoft.UI.Xaml.Automation.Peers.AutomationPeer? Peer(UIElement? e) =>
            e is null ? null : Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(e);
        static bool Exposed(UIElement? e) => Peer(e) is { } p && (p.IsControlElement() || p.IsContentElement());

        // a11y.settings: the app hears what is set up, at the start (here from the PC) and when Windows says that it changed.
        var system = TepWinUIApplication.ReadSystemAccessibility();
        var calm = system.HasFlag(TepAccessibilitySettings.ReduceMotion);
        string Shown() => ctx.Find<TextBlock>(t => t.Text.StartsWith("Set up:", StringComparison.Ordinal))?.Text ?? "";
        string Says(TepAccessibilitySettings s) =>
            $"Set up: {s.HasFlag(TepAccessibilitySettings.ScreenReader)} {s.HasFlag(TepAccessibilitySettings.ReduceMotion)} {s.HasFlag(TepAccessibilitySettings.IncreaseContrast)}, at first {calm}".ToLowerInvariant();
        ctx.Expect(Shown().ToLowerInvariant() == Says(system), $"a11y.settings: the app should say '{Says(system)}' ('{Shown()}')");
        try
        {
            foreach (var settings in new[] { TepAccessibilitySettings.ScreenReader | TepAccessibilitySettings.ReduceMotion, TepAccessibilitySettings.IncreaseContrast, TepAccessibilitySettings.None })
            {
                TepWinUIApplication.ReadAccessibility = () => settings;
                NativeInput.SendMessageW(WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window), 0x001A, 0, 0); // WM_SETTINGCHANGE, to this window only
                await Task.Delay(300);
                ctx.Expect(Shown().ToLowerInvariant() == Says(settings), $"a11y.settings: after a change the app should say '{Says(settings)}' ('{Shown()}')");
            }
        }
        finally
        {
            TepWinUIApplication.ReadAccessibility = TepWinUIApplication.ReadSystemAccessibility;
            TepWinUIApplication.SyncAccessibility();
        }

        // a11y.announcement: a screen reader hears what the app announces, from an action and later from a task.
        var listener = await AnnouncementListener.StartAsync(WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window));
        // A listener in the window's own process hears each notification twice; a screen reader, outside of it, once.
        Peer(ctx.TextBlockWith("Volume"))?.RaiseNotificationEvent(Microsoft.UI.Xaml.Automation.Peers.AutomationNotificationKind.Other,
            Microsoft.UI.Xaml.Automation.Peers.AutomationNotificationProcessing.All, "One", "One");
        await Task.Delay(500);
        var times = listener.Heard.Count(t => t == "One");
        ctx.Expect(times > 0, "a11y.announcement: the listener should hear a notification at all");
        listener.Heard.Clear();
        await ctx.InvokeButtonAsync("Announce");
        await Task.Delay(1000);
        ctx.Expect(listener.Heard.SequenceEqual(new[] { "Volume is 50 percent", "Still 50 percent" }.SelectMany(t => Enumerable.Repeat(t, times))),
            $"a11y.announcement: both announcements should be heard, once and in order (heard: {string.Join(" | ", listener.Heard)})");

        // a11y.text-size: likewise. What Windows does to the texts themselves is not to be seen here.
        try
        {
            foreach (var (scale, says) in new[] { (1.0, "Text: large, gap 10"), (2.25, "Text: accessibility5, gap 23"), (1.0, "Text: large, gap 10") })
            {
                TepWinUIApplication.ReadTextScale = () => scale;
                NativeInput.SendMessageW(WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window), 0x001A, 0, 0);
                await Task.Delay(300);
                ctx.Expect(ctx.TextBlockWith(says) is not null, $"a11y.text-size: at {scale} the app should say '{says}' ('{ctx.Find<TextBlock>(t => t.Text.StartsWith("Text: "))?.Text}')");
            }
        }
        finally
        {
            TepWinUIApplication.ReadTextScale = TepWinUIApplication.ReadSystemTextScale;
            TepWinUIApplication.SyncAccessibility();
        }
        await CheckTextSizesAsync(ctx);

        // a11y.value: the value is exposed with the element and follows state.
        ctx.Expect(Peer(ctx.TextBlockWith("Volume"))?.GetItemStatus() == "50 percent",
            $"a11y.value: 'Volume' should report '50 percent', got '{Peer(ctx.TextBlockWith("Volume"))?.GetItemStatus()}'");
        await ctx.InvokeButtonAsync("Louder");
        await Task.Delay(300);
        ctx.Expect(Peer(ctx.TextBlockWith("Volume"))?.GetItemStatus() == "60 percent",
            "a11y.value: the value should update with state (60 percent)");

        // a11y.button-name: a button whose label is views is named by their text, and the name follows state.
        string[] Names() => ctx.TepElements().OfType<Control>().Where(c => c is Button or DropDownButton).Select(c => Peer(c)?.GetName() ?? "").ToArray();
        var names = Names();
        ctx.Expect(names.Contains("Report, 60 pages"), $"a11y.button-name: an icon and two texts should read 'Report, 60 pages' (names: {string.Join(" | ", names)})");
        ctx.Expect(names.Contains("Remove report") && !names.Contains("X mark"), "a11y.button-name: an .accessibilityLabel should win over the label's text");
        ctx.Expect(names.Contains("Sort"), $"a11y.button-name: a menu should be named by its label, not its items (names: {string.Join(" | ", names)})");
        await ctx.InvokeButtonAsync("Louder");
        await Task.Delay(300);
        ctx.Expect(Names().Contains("Report, 70 pages"), "a11y.button-name: the name should follow the label's text");

        // a11y.tap-name: a view with a tap gesture is a button to UI Automation, so it needs a name too.
        var taps = ctx.TepElements().OfType<TepWinUI.Host.TepTapGestureHost>().Select(t => Peer(t)?.GetName() ?? "").ToArray();
        ctx.Expect(taps.Contains("Open, 70 files"), $"a11y.tap-name: its texts should name it (names: {string.Join(" | ", taps)})");
        ctx.Expect(taps.Contains("Drawing of two bars"), $"a11y.tap-name: the first label should name it, not every label in it (names: {string.Join(" | ", taps)})");

        // a11y.combine: one element with all of its texts and values, beside the button in it.
        var together = ctx.TepElements().OfType<Panel>().FirstOrDefault(p => Peer(p)?.GetName() == "Tonight, Wind, 70 km/h");
        ctx.Expect(together is not null && Exposed(together), "a11y.combine: the views should be one element with their texts and values");
        ctx.Expect(!Exposed(ctx.TextBlockWith("Tonight")) && !Exposed(ctx.TextBlockWith("Wind")), "a11y.combine: the texts in it should not be read on their own as well");
        ctx.Expect(ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Details") is { } details && Exposed(details), "a11y.combine: a button in it should still be reachable");

        // a11y.tap-focusable: a tap around a view that has the keyboard's focus adds no element of its own.
        var chart = ctx.TepElements().OfType<Panel>().FirstOrDefault(p => p.IsTabStop && Peer(p)?.GetName() == "Tide chart");
        DependencyObject? around = chart;
        while (around is not null and not TepWinUI.Host.TepTapGestureHost) around = Microsoft.UI.Xaml.Media.VisualTreeHelper.GetParent(around);
        ctx.Expect(chart is not null && around is UIElement tapped && Peer(tapped) is { } quiet && !quiet.IsControlElement() && !quiet.IsContentElement(), "a11y.tap-focusable: only the view itself should be read");

        // a11y.hidden: hidden views and everything inside them are not exposed; others are.
        var star = ctx.TepElements().OfType<FontIcon>().FirstOrDefault();
        ctx.Expect(star is not null && !Exposed(star), "a11y.hidden: the hidden star image should not be exposed");
        ctx.Expect(!Exposed(ctx.TextBlockWith("Decorative A")) && !Exposed(ctx.TextBlockWith("Decorative B")),
            "a11y.hidden: text inside a hidden stack should not be exposed");
        ctx.Expect(Exposed(ctx.TextBlockWith("Announced")) && Exposed(ctx.TextBlockWith("Volume")),
            "a11y.hidden: views that aren't hidden stay exposed");

        // hit.*: a transparent pane, or one that allows no hit testing, lets clicks through.
        bool Hits(string text)
        {
            if (ctx.TextBlockWith(text) is not { } target) return false;
            // Hit testing takes window coordinates; the nearest button to the pointer gets the click.
            var center = target.TransformToVisual(null).TransformPoint(new(target.ActualWidth / 2, target.ActualHeight / 2));
            var hits = Microsoft.UI.Xaml.Media.VisualTreeHelper.FindElementsInHostCoordinates(center, target.XamlRoot.Content).ToList();
            return ReferenceEquals(hits.FirstOrDefault(), target);
        }
        Button? ButtonNamed(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null and not Button) at = Microsoft.UI.Xaml.Media.VisualTreeHelper.GetParent(at);
            return at as Button;
        }
        SelectorBarItem? Tab() => ctx.Find<SelectorBarItem>(i => i.Text == "First");
        ctx.Expect(Hits("Back pane (0)"), "hit.transparent: clicks should pass through the transparent pane to the one behind");
        ctx.Expect(!Exposed(ButtonNamed("Front pane")), "a11y.transparent: a view at opacity 0 should not be exposed");
        ctx.Expect(Tab() is { } hiddenTab && !Exposed(hiddenTab), "a11y.parts: a hidden selector bar's items should not be exposed");
        // focus.transparent: Tab goes past what is at opacity 0, in both directions.
        string Step(string from, Microsoft.UI.Xaml.Input.FocusNavigationDirection direction)
        {
            ButtonNamed(from)?.Focus(FocusState.Keyboard);
            Microsoft.UI.Xaml.Input.FocusManager.TryMoveFocus(direction, new() { SearchRoot = ctx.Root.XamlRoot.Content });
            return Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot) switch
            {
                SelectorBarItem item => item.Text,
                FrameworkElement view => VisualTreeDump.TextOf(view) ?? view.GetType().Name,
                _ => "nothing",
            };
        }
        var (next, previous) = (Microsoft.UI.Xaml.Input.FocusNavigationDirection.Next, Microsoft.UI.Xaml.Input.FocusNavigationDirection.Previous);
        var stop = Step("Back pane (0)", next);
        ctx.Expect(stop == "Under a tint", $"focus.transparent: after the pane that shows comes what follows the hidden one, not '{stop}'");
        stop = Step("Under a tint", previous);
        ctx.Expect(stop == "Back pane (0)", $"focus.transparent: and backwards the same, not '{stop}'");
        ctx.Expect(Hits("Under a tint"), "hit.disallowed: clicks should pass through .allowsHitTesting(false)");
        await ctx.InvokeButtonAsync("Switch panes");
        await Task.Delay(300);
        ctx.Expect(Hits("Front pane"), "hit.transparent: the pane takes clicks again once it shows");
        ctx.Expect(Exposed(ButtonNamed("Front pane")), "a11y.transparent: the pane is exposed again once it shows");
        ctx.Expect(Exposed(Tab()), "a11y.parts: they are exposed again once the pane shows");
        ctx.Expect(ButtonNamed("Back pane (0)") is { } back && !Exposed(back), "a11y.transparent: the pane now hidden should not be exposed");
        stop = Step("Front pane", next);
        ctx.Expect(stop == "First", $"focus.transparent: the pane has its stops again once it shows, not '{stop}'");
        stop = Step("Front pane", previous);
        ctx.Expect(stop is not ("Back pane (0)" or "Front pane" or "nothing"), $"focus.transparent: the pane now hidden should have none ('{stop}')");
        await ctx.CaptureAsync("a11y");
    }

    /// <summary>
    /// TepCommandsDemoApp: .commands render as a MenuBar above the window content, with
    /// CommandGroups in their standard menus, and menu items run the Buttons' actions
    /// (strata-637.23, docs/conformance/commands.md).
    /// </summary>
    private static async Task CheckCommandsAsync(HarnessContext ctx)
    {
        var bar = ctx.Find<MenuBar>(_ => true);
        if (bar is null)
        {
            ctx.Expect(false, "commands.menubar: no MenuBar for the window's .commands");
            return;
        }
        var titles = bar.Items.Select(i => i.Title).ToList();
        ctx.Expect(titles.SequenceEqual(new[] { "File", "Edit", "View", "Tools", "Help" }),
            $"commands.menubar: menus should be File, Edit, View, Tools, Help (were {string.Join(", ", titles)})");
        var content = ctx.BoundsOfText("Last command: None");
        ctx.Expect(content is { } c && c.Top >= ctx.BoundsOf(bar).Bottom,
            "commands.menubar: the window content sits below the menu bar");

        MenuFlyoutItemBase? Item(string menu, string text) =>
            bar.Items.FirstOrDefault(i => i.Title == menu)?.Items.FirstOrDefault(i => i switch
            {
                MenuFlyoutItem m => m.Text == text,
                MenuFlyoutSubItem s => s.Text == text,
                _ => false,
            });
        async Task InvokeAsync(MenuFlyoutItem? item, string what)
        {
            if (item is null) { ctx.Expect(false, $"commands: no menu item '{what}'"); return; }
            var peer = Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(item);
            if (peer?.GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.Invoke) is Microsoft.UI.Xaml.Automation.Provider.IInvokeProvider invoker) invoker.Invoke();
            else if (peer?.GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.Toggle) is Microsoft.UI.Xaml.Automation.Provider.IToggleProvider toggler) toggler.Toggle();
            else ctx.Expect(false, $"commands: '{what}' can't be invoked");
            await Task.Delay(300);
        }

        var undo = (Item("Edit", "Undo"), Item("Edit", "Redo"));
        ctx.Expect(undo is ({ IsEnabled: false }, { IsEnabled: false }), "commands.menubar: every menu bar has Undo and Redo, off while there is nothing to undo");

        // commands.invoke: choosing an item runs its Button's action.
        await InvokeAsync(Item("Tools", "Run Tool") as MenuFlyoutItem, "Run Tool");
        ctx.Expect(ctx.TextBlockWith("Last command: Run Tool") is not null, "commands.invoke: Tools ▸ Run Tool should run its action");
        await InvokeAsync(Item("File", "New Item") as MenuFlyoutItem, "New Item");
        ctx.Expect(ctx.TextBlockWith("Last command: New Item") is not null, "commands.invoke: File ▸ New Item (CommandGroup after .newItem) should run its action");
        var more = Item("Tools", "More") as MenuFlyoutSubItem;
        await InvokeAsync(more?.Items.OfType<MenuFlyoutItem>().FirstOrDefault(i => i.Text == "Deep Tool"), "More ▸ Deep Tool");
        ctx.Expect(ctx.TextBlockWith("Last command: Deep Tool") is not null, "commands.invoke: a nested Menu becomes a submenu whose items run");
        await InvokeAsync(Item("Help", "Tep Help") as MenuFlyoutItem, "Tep Help");
        ctx.Expect(ctx.TextBlockWith("Last command: Help") is not null, "commands.invoke: Help ▸ Tep Help should run its action");

        // commands.toggle: a Toggle is a checkable item bound to its state.
        var toggle = bar.Items.FirstOrDefault(i => i.Title == "View")?.Items.OfType<ToggleMenuFlyoutItem>().FirstOrDefault();
        ctx.Expect(toggle is { Text: "Show Sidebar", IsChecked: true }, "commands.toggle: View ▸ Show Sidebar should be a checked item");
        await InvokeAsync(toggle, "Show Sidebar");
        ctx.Expect(ctx.TextBlockWith("Sidebar hidden") is not null, "commands.toggle: unchecking it should update the bound state");

        // commands.shortcut: .keyboardShortcut becomes the item's accelerator (shown in the menu).
        static string Accel(MenuFlyoutItemBase? i) => i?.KeyboardAccelerators.FirstOrDefault() is { } a ? $"{a.Modifiers}+{a.Key}" : "none";
        ctx.Expect(Accel(Item("File", "New Item")) == "Control+N", $"commands.shortcut: New Item should be Ctrl+N (was {Accel(Item("File", "New Item"))})");
        ctx.Expect(Accel(Item("Tools", "Run Tool")) == "Control, Shift+R", $"commands.shortcut: Run Tool should be Ctrl+Shift+R (was {Accel(Item("Tools", "Run Tool"))})");
        ctx.Expect(bar.Items.FirstOrDefault(i => i.Title == "Tools")?.Items.OfType<MenuFlyoutSeparator>().Any() == true,
            "commands.menubar: a Divider in a menu is a separator");

        // commands.open: every menu opens, whatever keys its items have.
        foreach (var menu in bar.Items)
        {
            var peer = Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(menu);
            var opener = peer?.GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.ExpandCollapse) as Microsoft.UI.Xaml.Automation.Provider.IExpandCollapseProvider;
            opener?.Expand();
            await Task.Delay(500);
            ctx.Expect(opener?.ExpandCollapseState == Microsoft.UI.Xaml.Automation.ExpandCollapseState.Expanded, $"commands.open: {menu.Title} should open");
            // Changing the View menu's toggle above has built that menu again.
            var shown = ctx.AllIncludingPopups().OfType<MenuFlyoutItemBase>().Count();
            ctx.Expect(shown == menu.Items.Count, $"commands.open: {menu.Title} should show its {menu.Items.Count} items, not {shown}");
            // WinUI leaves the focus on the pop-up now and then, about every other time.
            var focused = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
            var first = menu.Items.FirstOrDefault(i => i.IsEnabled && i is not MenuFlyoutSeparator);
            ctx.Expect(first is null || focused as UIElement == first, $"commands.keys: the arrow keys should start from {menu.Title}'s first item, but the focus is on {focused?.GetType().Name}");
            opener?.Collapse();
            await Task.Delay(200);
        }

        // commands.access-letters: Alt, a menu's letter and an item's letter run the item, also inside a submenu.
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Menu);
        await Task.Delay(300);
        await ctx.CaptureAsync("commands-letters");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.T);
        await Task.Delay(500);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.R);
        await Task.Delay(500);
        ctx.Expect(ctx.TextBlockWith("Last command: Run Tool") is not null, "commands.access-letters: Alt, T, R should run Tools ▸ Run Tool");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Menu);
        await Task.Delay(300);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.T);
        await Task.Delay(500);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.M);
        await Task.Delay(500);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.D);
        await Task.Delay(500);
        ctx.Expect(ctx.TextBlockWith("Last command: Deep Tool") is not null, "commands.access-letters: Alt, T, M, D should run Tools ▸ More ▸ Deep Tool");

        // commands.keys: an item that the arrow keys reach shows its shortcut once, not again in a tooltip.
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Menu);
        await Task.Delay(300);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.T);
        await Task.Delay(500);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Down);
        await Task.Delay(300);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Up);
        await Task.Delay(1500);
        var runTool = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot) as MenuFlyoutItem;
        ctx.Expect(runTool?.Text == "Run Tool", $"commands.keys: Down and Up should lead back to Run Tool, not {runTool?.Text}");
        ctx.Expect(!ctx.AllIncludingPopups().OfType<ToolTip>().Any(), "commands.keys: Run Tool should not repeat its shortcut in a tooltip");
        ctx.Expect(ctx.AllIncludingPopups().OfType<TextBlock>().Any(t => t.ActualWidth > 0 && t.Text.Length > 0 && t.Text == runTool?.KeyboardAcceleratorTextOverride), "commands.keys: Run Tool should show its shortcut");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Enter);
        await Task.Delay(500);
        ctx.Expect(ctx.TextBlockWith("Last command: Run Tool") is not null, "commands.keys: Enter should run Run Tool");
        await ctx.CaptureAsync("commands");
    }

    /// <summary>Assets/tepui-sample.png: 160×80, left half red, right half blue.</summary>
    private static void WriteSampleImage()
    {
        const int w = 160, h = 80;
        var raw = new byte[h * (1 + w * 4)];
        for (var y = 0; y < h; y++)
        {
            var row = y * (1 + w * 4);
            for (var x = 0; x < w; x++)
            {
                var p = row + 1 + x * 4;
                (raw[p], raw[p + 1], raw[p + 2], raw[p + 3]) = x < w / 2 ? ((byte)220, (byte)40, (byte)40, (byte)255) : ((byte)40, (byte)80, (byte)220, (byte)255);
            }
        }
        using var z = new MemoryStream();
        using (var zs = new System.IO.Compression.ZLibStream(z, System.IO.Compression.CompressionLevel.Optimal, leaveOpen: true)) zs.Write(raw);
        static uint Crc(ReadOnlySpan<byte> data)
        {
            var c = 0xFFFFFFFFu;
            foreach (var b in data) { c ^= b; for (var k = 0; k < 8; k++) c = (c & 1) != 0 ? 0xEDB88320u ^ (c >> 1) : c >> 1; }
            return ~c;
        }
        static void Chunk(Stream s, string type, byte[] data)
        {
            var len = new byte[4]; System.Buffers.Binary.BinaryPrimitives.WriteUInt32BigEndian(len, (uint)data.Length); s.Write(len);
            var td = System.Text.Encoding.ASCII.GetBytes(type).Concat(data).ToArray(); s.Write(td);
            var crc = new byte[4]; System.Buffers.Binary.BinaryPrimitives.WriteUInt32BigEndian(crc, Crc(td)); s.Write(crc);
        }
        var ihdr = new byte[13];
        System.Buffers.Binary.BinaryPrimitives.WriteUInt32BigEndian(ihdr, w);
        System.Buffers.Binary.BinaryPrimitives.WriteUInt32BigEndian(ihdr.AsSpan(4), h);
        ihdr[8] = 8; ihdr[9] = 6; // 8-bit RGBA
        var dir = Path.Combine(AppContext.BaseDirectory, "Assets");
        Directory.CreateDirectory(dir);
        using var f = File.Create(Path.Combine(dir, "tepui-sample.png"));
        f.Write(new byte[] { 137, 80, 78, 71, 13, 10, 26, 10 });
        Chunk(f, "IHDR", ihdr);
        Chunk(f, "IDAT", z.ToArray());
        Chunk(f, "IEND", Array.Empty<byte>());
    }

    /// <summary>
    /// TepStylesDemoView: picker, text field and list styles, .tint, .badge and Image content
    /// modes (strata-637.7, docs/conformance/styles.md).
    /// </summary>
    private static async Task CheckTableAsync(HarnessContext ctx)
    {
        IEnumerable<string> RowNames() => ctx.TepElements().OfType<TextBlock>().Select(t => t.Text).Where(t => t.StartsWith("Item "));
        var scroller = ctx.Find<ScrollViewer>(s => s.Content is StackPanel p && p.Children.OfType<TepWinUI.Host.TepTapGestureHost>().Any());

        // table.window: 1,000 rows, of which only a window is materialized; the scroll range is the whole table.
        var materialized = RowNames().Count();
        ctx.Expect(materialized is > 0 and <= 60 && RowNames().Contains("Item 0"),
            $"table.window: only a window of the 1,000 rows should be materialized (found {materialized})");
        ctx.Expect(scroller is not null && scroller.ExtentHeight > 900 * 25,
            $"table.window: the scroll range should cover all 1,000 rows (extent {scroller?.ExtentHeight:F0})");

        // Scrolling to the middle moves the window there.
        if (scroller is not null)
        {
            scroller.ChangeView(null, scroller.ExtentHeight / 2, null, disableAnimation: true);
            for (var i = 0; i < 20 && !RowNames().Contains("Item 500"); i++) await Task.Delay(100);
            ctx.Expect(RowNames().Contains("Item 500") && !RowNames().Contains("Item 0") && RowNames().Count() <= 60,
                $"table.window: scrolling to the middle should materialize rows around 500 (rows {RowNames().FirstOrDefault()}…{RowNames().LastOrDefault()})");
            var item500 = ctx.TextBlockWith("Item 500");
            ctx.Expect(item500 is not null && ctx.BoundsOf(item500) is var b500 && b500.Top >= ctx.BoundsOf(scroller).Top - 1 && b500.Bottom <= ctx.BoundsOf(scroller).Bottom + 1,
                "table.window: the rows materialized for the middle should be the ones in view");
            scroller.ChangeView(null, 0, null, disableAnimation: true);
            for (var i = 0; i < 20 && !RowNames().Contains("Item 0"); i++) await Task.Delay(100);
        }

        // table.keyboard: Down moves the selection one row, End goes to the last row.
        var first = ctx.Find<TepWinUI.Host.TepTapGestureHost>(r => r.Tag is int i && i == 0);
        if (first is not null)
        {
            await ctx.InvokeAsync(first, "row 0");
            ctx.ExpectText("Selected: 0");
            first.Focus(FocusState.Keyboard);
            await Task.Delay(100);
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Down);
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Down);
            await Task.Delay(300);
            ctx.ExpectText("Selected: 2");
            var focused = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot) as FrameworkElement;
            ctx.Expect(focused is TepWinUI.Host.TepTapGestureHost { Tag: 2 },
                $"table.keyboard: focus should follow the selection to row 2 (focused {focused?.GetType().Name} {focused?.Tag})");
            await ctx.PressKeyAsync(Windows.System.VirtualKey.End);
            for (var i = 0; i < 20 && ctx.TextBlockWith("Selected: 999") is null; i++) await Task.Delay(100);
            ctx.ExpectText("Selected: 999");
            await Task.Delay(500);
            ctx.Expect(RowNames().Contains("Item 999"), "table.keyboard: End should scroll the last row into view");
        }
        else ctx.Expect(false, "table.keyboard: row 0 missing");

        // table.columns: "Kind" starts hidden; the header's column menu shows it.
        var headerKind = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Kind");
        ctx.Expect(headerKind is null && ctx.TextBlockWith("Odd") is null && ctx.TextBlockWith("Even") is null,
            "table.columns: .defaultVisibility(.hidden) should hide the Kind column");
        var header = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Name");
        var headerGrid = header is null ? null : VisualTreeHelper.GetParent(header) as Grid;
        var menu = headerGrid?.ContextFlyout as MenuFlyout;
        var items = menu?.Items.OfType<ToggleMenuFlyoutItem>().ToList() ?? new();
        ctx.Expect(items.Select(i => $"{i.Text}:{i.IsChecked}").SequenceEqual(new[] { "Name:True", "Size:True", "Kind:False" }),
            $"table.columns: the header's column menu should list Name, Size (shown) and Kind (hidden) (was [{string.Join(", ", items.Select(i => $"{i.Text}:{i.IsChecked}"))}])");
        if (items.FirstOrDefault(i => i.Text == "Kind") is { } kindItem)
        {
            var peer = new Microsoft.UI.Xaml.Automation.Peers.ToggleMenuFlyoutItemAutomationPeer(kindItem);
            peer.Toggle();
            for (var i = 0; i < 20 && ctx.TextBlockWith("Odd") is null; i++) await Task.Delay(100);
            ctx.Expect(ctx.TepElements().OfType<Button>().Any(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Kind") && ctx.TextBlockWith("Odd") is not null,
                "table.columns: checking Kind in the column menu should show the column");
        }

        // table.width: .width(90) makes Size 90 wide; Name takes the rest (the header was rebuilt above).
        await Task.Delay(300);
        header = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Name");
        var sizeHeader = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Size");
        ctx.Expect(sizeHeader is not null && Math.Abs(sizeHeader.ActualWidth - 90) <= 1 && header is not null && header.ActualWidth > 120,
            $"table.width: .width(90) should make Size 90 wide (was {sizeHeader?.ActualWidth:F0}; Name {header?.ActualWidth:F0})");
        await ctx.CaptureAsync("table");
    }

    private static async Task CheckMotionAsync(HarnessContext ctx)
    {
        // motion.animation-modifier: .animation(_:value:) fades the opacity change over 1 s.
        double Shown() => ctx.TextBlockWith("Fading text") is { } text ? AncestorsAndSelf(text).Select(e => e.Opacity).Aggregate(1.0, (p, o) => p * o) : -1;
        var shown = new List<double>();
        void OnRendering(object? sender, object e) => shown.Add(Shown());
        Microsoft.UI.Xaml.Media.CompositionTarget.Rendering += OnRendering;
        await ctx.InvokeButtonAsync("Dim");
        await Task.Delay(400);
        var midway = Shown();
        await Task.Delay(1000);
        Microsoft.UI.Xaml.Media.CompositionTarget.Rendering -= OnRendering;
        var settled = Shown();
        // motion.display-frames: what moves has a new place in each frame of the display. A few can go to other work.
        var fading = shown.Where(o => o is > 0.301 and < 0.999).ToList();
        var steps = fading.Distinct().Count();
        ctx.Expect(fading.Count > 10 && steps >= fading.Count * 0.8, $"motion.display-frames: a fade should change in nearly every frame ({steps} steps in {fading.Count} frames)");
        ctx.Expect(midway is > 0.35 and < 0.95 && Math.Abs(settled - 0.3) < 0.01,
            $"motion.animation-modifier: .animation(.easeInOut(duration: 1), value:) should fade to 0.3 over 1 s (opacity {midway:F2} at 0.4 s, {settled:F2} after)");

        // motion.with-animation: views that move because of withAnimation slide (implicit Offset
        // animation), then go back to snapping once it has run.
        await ctx.InvokeButtonAsync("Details");
        await Task.Delay(150);
        var details = ctx.TextBlockWith("Details panel");
        var footer = ctx.TextBlockWith("Footer");
        bool Slides(UIElement? e) => e is not null && AncestorsAndSelf(e).Any(a =>
            Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementVisual(a).ImplicitAnimations?.ContainsKey("Offset") == true);
        ctx.Expect(details is not null, "motion.with-animation: withAnimation { showDetails.toggle() } should insert the details");
        ctx.Expect(Slides(footer), "motion.with-animation: the footer should slide to its new place under withAnimation");
        await Task.Delay(1500);
        ctx.Expect(!Slides(ctx.TextBlockWith("Footer")), "motion.with-animation: after the animation the footer should snap again (no implicit Offset left)");

        // motion.transition: an unanimated change has no transition; removing the details under
        // withAnimation keeps it drawing (hide animation) while it scales out.
        await ctx.InvokeButtonAsync("Details");
        await Task.Delay(400);
        ctx.Expect(ctx.TextBlockWith("Details panel") is { } leaving && ctx.BoundsOf(leaving) is { Width: var narrower } && narrower > 1 && narrower < leaving.ActualWidth * 0.95,
            "motion.transition: on its way out the details should still show, smaller");
        await Task.Delay(1000);
        ctx.Expect(ctx.TextBlockWith("Details panel") is null, "motion.transition: toggling again should remove the details");
        await Task.Delay(1500);

        // motion.drag-source / motion.drop-destination
        var dragMe = ctx.TextBlockWith("Drag me");
        ctx.Expect(dragMe is not null && AncestorsAndSelf(dragMe).OfType<FrameworkElement>().Any(e => e.CanDrag),
            "motion.drag-source: .draggable should make the view draggable (CanDrag)");
        var zoneText = ctx.TextBlockWith("Dropped: nothing");
        // AllowDrop is inherited, so the zone is the element that sets it; the label inherits it.
        var zone = zoneText is null ? null : AncestorsAndSelf(zoneText).OfType<FrameworkElement>()
            .FirstOrDefault(e => e.ReadLocalValue(UIElement.AllowDropProperty) is bool allow && allow);
        ctx.Expect(zone is not null && zoneText!.AllowDrop, "motion.drop-destination: .dropDestination should make the view, label included, accept drops (AllowDrop)");
        if (zone is not null && zoneText is not null)
        {
            var zb = ctx.BoundsOf(VisualTreeHelper.GetParent(zoneText) as FrameworkElement ?? zoneText);
            var tb = ctx.BoundsOf(zoneText);
            ctx.Expect(Math.Abs((zb.Top + zb.Bottom) / 2 - (tb.Top + tb.Bottom) / 2) < 2 && Math.Abs((zb.Left + zb.Right) / 2 - (tb.Left + tb.Right) / 2) < 2 && Math.Abs(zb.Width - 220) < 1,
                $"motion.drop-destination: the zone text should be centered in its 220x60 frame (frame {zb}, text {tb})");
        }
        if (zone is not null && ctx.Renderer?.HandleOf(zone) is ulong zoneHandle)
        {
            ctx.Renderer.DeliverDrop(zoneHandle, new[] { "hello", "world" });
            await Task.Delay(300);
            ctx.Expect(ctx.TextBlockWith("Dropped: hello,world") is not null,
                "motion.drop-destination: dropped items should reach the action (\"Dropped: hello,world\")");
        }
        else
        {
            ctx.Expect(false, "motion.drop-destination: the drop zone should map back to its node");
        }
        await ctx.CaptureAsync("motion");
    }

    private static IEnumerable<UIElement> AncestorsAndSelf(DependencyObject start)
    {
        for (var e = start; e is not null; e = VisualTreeHelper.GetParent(e))
        {
            if (e is UIElement u) yield return u;
        }
    }

    /// <summary>TepSlidersDemoView: what the native slider lacks, and when its thumb is held.</summary>
    private static async Task CheckSlidersAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("start");
        Slider? Named(string name) => ctx.Find<Slider>(s => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(s) == name);
        static T? Part<T>(DependencyObject from, string name) where T : FrameworkElement
        {
            for (var i = 0; i < Microsoft.UI.Xaml.Media.VisualTreeHelper.GetChildrenCount(from); i++)
            {
                var child = Microsoft.UI.Xaml.Media.VisualTreeHelper.GetChild(from, i);
                if (child is T element && element.Name == name) return element;
                if (Part<T>(child, name) is { } inner) return inner;
            }
            return null;
        }
        if (Named("Level") is not { } level || Named("Balance") is not { } balance || Named("Part") is not { } part || Named("Bare") is not { } bare)
        {
            ctx.Expect(false, "controls.slider-details: four sliders should show");
            return;
        }
        Windows.Foundation.Rect Thumb(Slider slider) => ctx.BoundsOf(Part<FrameworkElement>(slider, "HorizontalThumb")!);
        static double Middle(Windows.Foundation.Rect r) => r.Left + r.Width / 2;

        // The labels stand under their values: 5 is where the thumb is.
        var five = ctx.BoundsOfText("At 5");
        ctx.Expect(five is { } label && Math.Abs(Middle(label) - Middle(Thumb(level))) < 1 && label.Top >= Thumb(level).Bottom - 6,
            $"controls.slider-details: the label of 5 should be under the thumb at 5 ({five} and {Thumb(level)})");
        ctx.Expect(ctx.BoundsOfText("At 0") is not null && ctx.BoundsOfText("At 10") is not null, "controls.slider-details: each label should show");

        var filled = Part<Grid>(balance, "HorizontalTemplate")!.Children.OfType<Microsoft.UI.Xaml.Shapes.Rectangle>().Last();
        var bounds = ctx.BoundsOf(filled);
        var track = ctx.BoundsOf(Part<FrameworkElement>(balance, "HorizontalTrackRect")!);
        // The thumb and each end are placed on whole pixels, which are as large as a unit at 100 %.
        ctx.Expect(Math.Abs(bounds.Left - Middle(Thumb(balance))) < 1.6 && Math.Abs(bounds.Right - Middle(track)) < 1.6,
            $"controls.slider-details: from the neutral 50 to 25 the track should be filled ({Middle(track):F1} to {Middle(Thumb(balance)):F1}), not {bounds.Right:F1} to {bounds.Left:F1}");
        ctx.Expect(Part<FrameworkElement>(bare, "HorizontalThumb") is { Opacity: 0 } && Part<FrameworkElement>(part, "HorizontalThumb") is { Opacity: 1 },
            "controls.slider-details: only the last slider should have no thumb");

        // As a key does. A slider from 0 to 1 without a step moves in small steps.
        ctx.Expect(part.StepFrequency < 0.01 && Math.Abs(part.SmallChange - 0.01) < 1e-9, $"controls.slider: without a step any value can be chosen (steps of {part.StepFrequency})");
        level.Value = 10;
        await ctx.ExpectSoonAsync("Level 8", "controls.slider-details: no more than the enabled 8 should be chosen");
        ctx.Expect(level.Value == 8, $"controls.slider-details: the thumb should stop at 8 too, not at {level.Value}");
        await ctx.ExpectSoonAsync("Held ()", "controls.slider: a change without the pointer is a beginning and an end");
        await ctx.CaptureAsync("end");

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "controls.slider: the harness window is not in the foreground, so the mouse was not used"); return; }
        var from = Thumb(part);
        await mouse.MoveAsync(new(Middle(from), from.Top + from.Height / 2));
        await mouse.LeftAsync(down: true);
        await mouse.MoveAsync(new(Middle(from) + 30, from.Top + from.Height / 2));
        await mouse.MoveAsync(new(Middle(from) + 60, from.Top + from.Height / 2));
        ctx.ExpectText("Held ()[");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Held ()[]", "controls.slider: one drag should have one beginning and one end");
        ctx.Expect(part.Value > 0.51 && part.Value < 1, $"controls.slider: the thumb should have followed the pointer (at {part.Value})");
    }

    /// <summary>TepChangingPickerDemoView: the choices of a picker change while its list is open.</summary>
    private static async Task CheckChangingPickerAsync(HarnessContext ctx)
    {
        var combo = ctx.Find<ComboBox>(_ => true);
        if (combo is null)
        {
            ctx.Expect(false, "picker.changing: expected a ComboBox");
            return;
        }
        ComboBoxItem[] Rows() => ctx.AllIncludingPopups().OfType<ComboBoxItem>().Where(row => row.IsLoaded).ToArray();
        void Expect(string rows, string? highlighted, string text, string why)
        {
            var shown = string.Join(",", Rows().Select(VisualTreeDump.TextOf));
            var focus = Rows().Where(row => row.FocusState != FocusState.Unfocused).Select(VisualTreeDump.TextOf).FirstOrDefault();
            ctx.Expect(combo.IsDropDownOpen && shown == rows && focus == highlighted, $"picker.changing: {why}: open with '{rows}' at '{highlighted}', not {combo.IsDropDownOpen} with '{shown}' at '{focus}'");
            ctx.ExpectText(text);
            ctx.Expect(combo.SelectedItem as string == "Paris", $"picker.changing: {why}: the box should show Paris, not '{combo.SelectedItem}'");
        }
        combo.IsDropDownOpen = true;
        await Task.Delay(500);
        Rows().FirstOrDefault(row => VisualTreeDump.TextOf(row) == "Oslo")?.Focus(FocusState.Keyboard);
        Expect("Oslo,Paris,Quito", "Oslo", "Chosen Paris of 3", "at first");
        await ctx.InvokeButtonAsync("Add First");
        await Task.Delay(300);
        Expect("Accra,Oslo,Paris,Quito", "Oslo", "Chosen Paris of 4", "with one more above");
        await ctx.CaptureAsync("open");
        await ctx.InvokeButtonAsync("Remove Last");
        await Task.Delay(300);
        Expect("Accra,Oslo,Paris", "Oslo", "Chosen Paris of 3", "with the last one gone");
        combo.IsDropDownOpen = false;
        await Task.Delay(300);
        var box = VisualTreeDump.Walk(combo).OfType<TextBlock>().FirstOrDefault(t => t.Text == "Paris");
        ctx.Expect(box is { ActualWidth: > 20 }, "picker.changing: closed, the box should show Paris again");
        await ctx.CaptureAsync("closed");
    }

    /// <summary>TepListKeysLongDemoView: the same keys past headers and rows that aren't built yet.</summary>
    private static async Task CheckListKeysLongAsync(HarnessContext ctx)
    {
        // a11y.list: for a screen reader the rows are in a list, which knows all of them, also those not built.
        {
            var (top, second) = (RowPeer("A1"), RowPeer("B1"));
            AutomationPeer? RowPeer(string words)
            {
                var row = ctx.All().OfType<TepListRow>().FirstOrDefault(r => VisualTreeDump.Walk(r).OfType<TextBlock>().Any(t => t.Text == words));
                return row is null ? null : FrameworkElementAutomationPeer.CreatePeerForElement(row);
            }
            string Place(AutomationPeer? peer) => peer is null ? "not built" : $"{peer.GetAutomationControlType()} {peer.GetPositionInSet()} of {peer.GetSizeOfSet()}";
            ctx.Expect(Place(top) == "ListItem 1 of 1035", $"a11y.list: the first row should be 1 of 1035, not {Place(top)}");
            if (second is not null) ctx.Expect(Place(second) == "ListItem 31 of 1035", $"a11y.list: the first row of the second section should be 31 of 1035, not {Place(second)}");
            var list = ctx.All().OfType<TepListPanel>().FirstOrDefault();
            var listPeer = list is null ? null : FrameworkElementAutomationPeer.CreatePeerForElement(list);
            var choice = listPeer?.GetPattern(PatternInterface.Selection) as Microsoft.UI.Xaml.Automation.Provider.ISelectionProvider;
            ctx.Expect(listPeer?.GetAutomationControlType() == AutomationControlType.List && choice is { CanSelectMultiple: true }, "a11y.list: the rows should be in a list in which several can be chosen");
            var item = top?.GetPattern(PatternInterface.SelectionItem) as Microsoft.UI.Xaml.Automation.Provider.ISelectionItemProvider;
            ctx.Expect(item?.SelectionContainer is not null, "a11y.list: a row should know its list");
            item?.AddToSelection();
            await Task.Delay(300);
            ctx.Expect(choice?.GetSelection().Length == 1, $"a11y.list: the list should say which row is chosen ({choice?.GetSelection().Length})");
            item?.RemoveFromSelection();
            await Task.Delay(300);
            ctx.Expect(choice?.GetSelection().Length == 0, "a11y.list: and that none is");
        }
        const Windows.System.VirtualKey up = Windows.System.VirtualKey.Up, down = Windows.System.VirtualKey.Down;
        Grid? Row(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null and not Grid { IsTabStop: true }) at = VisualTreeHelper.GetParent(at);
            return at as Grid;
        }
        string? Shown() => ctx.Find<TextBlock>(t => t.Text.StartsWith("Many ", StringComparison.Ordinal))?.Text;
        async Task ExpectAsync(string expected, string why)
        {
            for (var i = 0; i < 30 && Shown() != expected; i++) await Task.Delay(50);
            ctx.Expect(Shown() == expected, $"lists.keys: {why} ('{Shown()}', not '{expected}')");
        }
        void ExpectFocus(string row, string why)
        {
            var list = ctx.BoundsOf(ctx.TepElements().OfType<ScrollViewer>().First());
            ctx.Expect(Row(row) is { } at && at.FocusState != FocusState.Unfocused && ctx.BoundsOf(at) is var box && box.Top >= list.Top - 1 && box.Bottom <= list.Bottom + 1,
                $"lists.keys: {why}: '{row}' should have the focus and be in view");
        }

        ctx.Expect(Row("A1")?.Focus(FocusState.Keyboard) == true, "lists.keys: 'A1' should take the focus");
        for (var i = 0; i < 29; i++) await ctx.PressKeyAsync(down);
        await ExpectAsync("Many 1, A30", "Down should reach the last row of a section, also those that weren't built");
        ExpectFocus("A30", "at the end of a section");
        await ctx.PressKeyAsync(down);
        await ExpectAsync("Many 1, B1", "and go past the next section's header");
        await ctx.PressKeyAsync(down);
        await ExpectAsync("Many 1, B3", "and past a row that can't be selected");
        await ctx.PressKeyAsync(up);
        await ctx.PressKeyAsync(up);
        await ExpectAsync("Many 1, A30", "Up should go the same way back");
        await ctx.CaptureAsync("sections");

        var watch = System.Diagnostics.Stopwatch.StartNew();
        await ctx.PressKeyAsync(Windows.System.VirtualKey.A, withControl: true);
        await ExpectAsync("Many 1034, ", "Ctrl+A should select every row that can be, built or not");
        HarnessApp.Log($"listkeyslong: Ctrl+A over 1035 rows took {watch.ElapsedMilliseconds} ms with 150 ms of waiting");
        ExpectFocus("A30", "after Ctrl+A");
        ctx.Expect(ctx.TepElements().OfType<TextBlock>().Count(t => t.Text == "Detail") < 150, "lists.keys: after Ctrl+A only the rows near the view should stay built");

        for (var i = 0; i < 5; i++) await ctx.PressKeyAsync(down);
        await ExpectAsync("Many 1, C1", "Down should select one row again");
        for (var i = 0; i < 70; i++) await ctx.PressKeyAsync(down, withShift: true);
        await ExpectAsync("Many 71, ", "Shift+Down should keep the rows it began with, which aren't built any more");
        ExpectFocus("C71", "far down");
        for (var i = 0; i < 3; i++) await ctx.PressKeyAsync(up, withShift: true);
        await ExpectAsync("Many 68, ", "and Shift+Up should take the last ones out");
        await ctx.CaptureAsync("long");

        const Windows.System.VirtualKey home = Windows.System.VirtualKey.Home, end = Windows.System.VirtualKey.End,
            pageUp = Windows.System.VirtualKey.PageUp, pageDown = Windows.System.VirtualKey.PageDown;
        int Built() => ctx.TepElements().OfType<TextBlock>().Count(t => t.Text == "Detail");
        async Task GoAsync(Windows.System.VirtualKey key, string row, string why)
        {
            await ctx.PressKeyAsync(key);
            await ExpectAsync($"Many 1, {row}", why);
            await Task.Delay(500); // the rows around it are built after the list has scrolled
            ExpectFocus(row, why);
        }
        await GoAsync(end, "C1000", "End should reach the last row, which wasn't built");
        ctx.Expect(Built() < 150, $"lists.keys: after End only the rows near the view should be built, not {Built()}");
        await ctx.CaptureAsync("end");
        await GoAsync(home, "A1", "and Home the first");

        // A page: the last row that shows with the first one at the top.
        await ctx.PressKeyAsync(pageDown);
        await Task.Delay(500);
        var paged = Shown()?.Split(' ')[^1] ?? "";
        ctx.Expect(int.TryParse(paged.TrimStart('A'), out var page) && page is > 3 and < 15, $"lists.keys: Page Down should go on by about what shows, not to '{paged}'");
        ExpectFocus(paged, "after Page Down");
        await GoAsync(pageUp, "A1", "and Page Up back");
        for (var i = 0; i < 12; i++) await ctx.PressKeyAsync(pageDown);
        await Task.Delay(500);
        var far = Shown()?.Split(' ')[^1] ?? "";
        ctx.Expect(far.StartsWith('C') && Row(far)?.FocusState is not (null or FocusState.Unfocused), $"lists.keys: Page Down should go past headers and to rows that weren't built ('{far}')");
        for (var i = 0; i < 12; i++) await ctx.PressKeyAsync(pageUp);
        await ExpectAsync("Many 1, A1", "and Page Up all the way back");

        await ctx.PressKeyAsync(pageDown, withShift: true);
        await ExpectAsync($"Many {page}, ", "Shift+Page Down should select what it goes past");
        await ctx.PressKeyAsync(home, withShift: true);
        await ExpectAsync("Many 1, A1", "and Shift+Home take it out again");
        watch.Restart();
        await ctx.PressKeyAsync(end, withShift: true);
        await ExpectAsync("Many 1034, ", "Shift+End should select every row that can be, built or not");
        HarnessApp.Log($"listkeyslong: Shift+End over 1035 rows took {watch.ElapsedMilliseconds} ms");
        await Task.Delay(500);
        ExpectFocus("C1000", "after Shift+End");
        await ctx.PressKeyAsync(home, withControl: true);
        await Task.Delay(500);
        ExpectFocus("A1", "after Ctrl+Home");
        await ExpectAsync("Many 1034, ", "with Ctrl only the focus should move");

        // lists.range: Shift+Space does what a click with Shift does, far from the row where the range begins.
        const Windows.System.VirtualKey space = Windows.System.VirtualKey.Space;
        await GoAsync(home, "A1", "Home should select one row again");
        await ctx.PressKeyAsync(end, withControl: true);
        await Task.Delay(500);
        watch.Restart();
        await ctx.PressKeyAsync(space, withShift: true);
        await ExpectAsync("Many 1034, ", "lists.range: from the first row to the last, those between that aren't built should be selected too");
        HarnessApp.Log($"listkeyslong: Shift+Space over 1035 rows took {watch.ElapsedMilliseconds} ms");
        await Task.Delay(500);
        ExpectFocus("C1000", "after Shift+Space");
        ctx.Expect(Built() < 150, $"lists.range: afterwards only the rows near the view should be built, not {Built()}");
        await ctx.CaptureAsync("range");
        for (var i = 0; i < 5; i++) await ctx.PressKeyAsync(up, withControl: true);
        await ctx.PressKeyAsync(space, withShift: true);
        await ExpectAsync("Many 1029, ", "lists.range: a range that ends earlier should be smaller");
        await GoAsync(end, "C1000", "End should select one row again");
        await ctx.PressKeyAsync(home, withControl: true);
        await Task.Delay(500);
        await ctx.PressKeyAsync(space, withShift: true);
        await ExpectAsync("Many 1034, ", "lists.range: and upwards, from a row that isn't built any more");
        await Task.Delay(500);
        ExpectFocus("A1", "after Shift+Space upwards");
        await GoAsync(end, "C1000", "End should select one row once more");
        await ctx.PressKeyAsync(home, withShift: true);
        await ExpectAsync("Many 1034, ", "Shift+Home should select every row that can be, built or not");
        await Task.Delay(500);
        ExpectFocus("A1", "after Shift+Home");
    }

    /// <summary>TepListKeysDemoView: the keys that select rows, as in Windows' own lists.</summary>
    private static async Task CheckListKeysAsync(HarnessContext ctx)
    {
        const Windows.System.VirtualKey up = Windows.System.VirtualKey.Up, down = Windows.System.VirtualKey.Down,
            enter = Windows.System.VirtualKey.Enter, space = Windows.System.VirtualKey.Space;
        Grid? Row(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null and not Grid { IsTabStop: true }) at = VisualTreeHelper.GetParent(at);
            return at as Grid;
        }
        void Focus(string row) => ctx.Expect(Row(row)?.Focus(FocusState.Keyboard) == true, $"lists.keys: '{row}' should take the focus");
        async Task PressAsync(string expected, string why, Windows.System.VirtualKey key, bool control = false, bool shift = false, int times = 1)
        {
            for (var i = 0; i < times; i++) await ctx.PressKeyAsync(key, control, shift);
            await Task.Delay(100);
            var shown = ctx.Find<TextBlock>(t => t.Text.StartsWith("Many ", StringComparison.Ordinal))?.Text;
            ctx.Expect(shown == expected, $"lists.keys: {why} ('{shown}', not '{expected}')");
        }
        Focus("Row 1");
        await PressAsync("Many 1, one 0, opened 0", "Enter should select a row that isn't selected", enter);
        await PressAsync("Many 1, one 0, opened 1", "Enter on the selected row should reach the view around the list", enter);
        await PressAsync("Many 2, one 0, opened 1", "Down should select the next row", down);
        await PressAsync("Many 2, one 0, opened 2", "and Enter should be for that one", enter);
        await PressAsync("Many 2 3 4, one 0, opened 2", "Shift+Down should add the rows it reaches", down, shift: true, times: 2);
        await PressAsync("Many 2 3, one 0, opened 2", "Shift+Up should take the last one out again", up, shift: true);
        await PressAsync("Many 2 3, one 0, opened 2", "Ctrl+Down should move the focus only", down, control: true, times: 2);
        await PressAsync("Many 2 3 5, one 0, opened 2", "Ctrl+Space should add the row with the focus", space, control: true);
        await PressAsync("Many 2 3, one 0, opened 2", "and take it out again", space, control: true);
        await PressAsync("Many 20, one 0, opened 2", "Down should go on to rows out of sight", down, times: 15);
        var list = ctx.BoundsOf(ctx.TepElements().OfType<ScrollViewer>().First());
        ctx.Expect(Row("Row 20") is { } reached && ctx.BoundsOf(reached) is var at && at.Top >= list.Top - 1 && at.Bottom <= list.Bottom + 1, "lists.keys: and bring them into view");
        await PressAsync("Many " + string.Join(" ", Enumerable.Range(1, 30)) + ", one 0, opened 2", "Ctrl+A should select all rows", Windows.System.VirtualKey.A, control: true);
        await PressAsync("Many 19, one 0, opened 2", "Up should select one row again", up);

        ctx.Expect(ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains("Info 19") == true)?.Focus(FocusState.Keyboard) == true, "lists.keys: a button in a row should take the focus");
        await PressAsync("Many 19, one 0, opened 2", "Ctrl+A on a button in a row should not select all", Windows.System.VirtualKey.A, control: true);

        Focus("Single 1");
        await PressAsync("Many 19, one 2, opened 2", "Down should select in a list with one selection too", down);
        await PressAsync("Many 19, one 2, opened 2", "where Ctrl+A does nothing", Windows.System.VirtualKey.A, control: true);
        await PressAsync("Many 19, one 2, opened 102", "Enter should run the primary action of the list for the selected row", enter);

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "lists.keys: the harness window is not in the foreground, so the mouse was not used"); return; }
        var single = ctx.BoundsOfText("Single 3")!.Value;
        await mouse.MoveAsync(new(single.Left + 6, single.Top + single.Height / 2));
        await mouse.DoubleClickAsync();
        await ctx.ExpectSoonAsync("Many 19, one 3, opened 103", "lists.keys: a double click should run it too");
    }

    /// <summary>TepMovingRowsDemoView, with the mouse: a click still chooses a row, and a drag moves it.</summary>
    private static async Task CheckMovingRowsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("start");
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "lists.move: the harness window is not in the foreground, so the mouse was not used"); return; }
        var list = ctx.BoundsOf(ctx.TepElements().OfType<ScrollViewer>().First());
        Windows.Foundation.Point At(string row, bool atEnd = false)
        {
            var text = ctx.BoundsOfText(row)!.Value;
            return new(atEnd ? list.Right - 40 : text.Left + 6, text.Top + text.Height / 2);
        }
        Task Drag(Windows.Foundation.Point from, Windows.Foundation.Point to) => DragAsync(ctx, mouse, from, to);

        async Task Click(Windows.Foundation.Point at)
        {
            await mouse.MoveAsync(at);
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
        }
        await Click(At("Two"));
        await ctx.ExpectSoonAsync("Chosen Two", "lists.selection: a click should choose a row that can be moved");
        await ctx.CaptureAsync("chosen");
        await Click(At("Number 2", atEnd: false));
        await ctx.ExpectSoonAsync("Many 2", "lists.selection: a row with a menu and a button in it should be chosen by a click beside them");
        await Click(At("Number 1"));
        await ctx.ExpectSoonAsync("Many 1", "lists.selection: a click should select that row only, also where several can be selected");
        ctx.Expect(Item("Number 1, Number 2") is null, "lists.selection: a section should be no row, only the rows in it");
        await mouse.MoveAsync(At("Number 2"));
        await mouse.DoubleClickAsync();
        await ctx.ExpectSoonAsync("Opened 1", "gestures.tap: a double click should open a row, also when the app takes long over the first click");
        ctx.ExpectText("Many 2");
        Item("Number 1")?.AddToSelection();
        await ctx.ExpectSoonAsync("Many 1 2", "lists.selection: a row can be added to those selected");
        Item("Number 1")?.RemoveFromSelection();
        await ctx.ExpectSoonAsync("Many 2", "lists.selection: and one taken out");
        Item("Tagged")?.AddToSelection();
        await ctx.ExpectSoonAsync("Many 2 3", "lists.selection: a row with a tag can be added too");
        ctx.Expect(Item("Tagged") is { IsSelected: true }, "lists.selection: and says that it is selected");
        await Click(At("Tagged"));
        await ctx.ExpectSoonAsync("Many 3", "lists.selection: a click selects only the row with the tag");
        await Click(At("Number 2", atEnd: false));
        await ctx.ExpectSoonAsync("Many 2", "lists.selection: and one beside it only that");

        await mouse.MoveAsync(At("Spot"));
        await ctx.ExpectSoonAsync("Pointer over ", "gestures.hover: .onHover should tell that the pointer is over the view");
        await Click(At("Spot"));
        await ctx.ExpectSoonAsync("Pointer over tapped 6", "gestures.tap: a tap should tell where it was in the view");
        await mouse.MoveAsync(At("Field"));
        await ctx.ExpectSoonAsync("Pointer away moved 6", "gestures.hover: .onContinuousHover should tell where the pointer is");
        await mouse.MoveAsync(At("Opened 1"));
        await ctx.ExpectSoonAsync("Pointer away left", "gestures.hover: and that it left");
        await Click(At("Info 1"));
        await ctx.ExpectSoonAsync("Chosen info 1", "lists.selection: a button in a row should be pressed");
        ctx.ExpectText("Many 2");
        await Click(At("Two", atEnd: true));
        await ctx.ExpectSoonAsync("Chosen Two", "lists.selection: a row should be chosen by a click at its empty end too");

        Microsoft.UI.Xaml.Automation.Provider.ISelectionItemProvider? Item(string name) => ctx.TepElements().OfType<Grid>()
            .Select(g => Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(g))
            .Where(p => p?.GetName() == name).Select(p => p.GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.SelectionItem))
            .OfType<Microsoft.UI.Xaml.Automation.Provider.ISelectionItemProvider>().FirstOrDefault();
        ctx.Expect(Item("Two") is { IsSelected: true } && Item("Four") is { IsSelected: false }, "lists.selection: only the chosen row should say that it is selected");
        Item("Four")?.Select();
        await ctx.ExpectSoonAsync("Chosen Four", "lists.selection: a screen reader should be able to choose a row");
        Item("Two")?.Select();
        await ctx.ExpectSoonAsync("Chosen Two", "lists.selection: and another one after it");
        await Drag(At("One"), At("Three"));
        await ctx.ExpectSoonAsync("Tasks Two Three One Four", "lists.move: a row dropped on one further down should take its place");
        await Drag(At("Four", atEnd: true), At("Two", atEnd: true));
        await ctx.ExpectSoonAsync("Tasks Four Two Three One", "lists.move: a row should be dragged by its empty end too");
        await Drag(At("Blue"), At("Red"));
        await ctx.ExpectSoonAsync("Notes Blue Red Green", "lists.move: rows without a selection should move too");
        await Drag(At("Green", atEnd: true), At("Blue", atEnd: true));
        await ctx.ExpectSoonAsync("Notes Green Blue Red", "lists.move: a plain row should be dragged by its empty end too");
        ctx.ExpectText("Chosen Two");
        await Drag(At("Right"), At("Left"));
        await ctx.ExpectSoonAsync("Buttons Right Left", "lists.move: rows that are buttons should move too");
        ctx.ExpectText("Chosen Two"); // a drag is no press
    }

    /// <summary>TepEditRowsDemoView: the trash can and the handle at the end of a row that is edited.</summary>
    private static async Task CheckEditRowsAsync(HarnessContext ctx)
    {
        List<ButtonBase> Named(string name) => ctx.All().OfType<ButtonBase>().Where(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == name)
            .OrderBy(b => ctx.BoundsOf(b).Top).ToList();
        var (deletes, handles) = (Named("Delete"), Named("Move"));
        ctx.Expect(deletes.Count == 4 && handles.Count == 4, $"lists.editing: each row should have a trash can and a handle ({deletes.Count}, {handles.Count})");
        if (deletes.Count != 4 || handles.Count != 4) return;
        var (row, trash, handle) = (ctx.BoundsOfText("Ash")!.Value, ctx.BoundsOf(deletes[0]), ctx.BoundsOf(handles[0]));
        ctx.Expect(trash.Left > row.Right && handle.Left >= trash.Right && Math.Abs(trash.Top + trash.Height / 2 - row.Top - row.Height / 2) < 3,
            $"lists.editing: they should be at the row's end ({row.Right:F0}, {trash.Left:F0}, {handle.Left:F0})");
        ctx.Expect(handle.Width >= 28 && handle.Height >= 28, $"lists.editing: the handle should be large enough to take hold of ({handle})");
        ctx.Expect(trash.Width < 60 && handle.Width < 60, $"lists.editing: as symbols, without words ({trash.Width:F0}, {handle.Width:F0})");
        await ctx.CaptureAsync("rows");

        await ctx.InvokeAsync(deletes[1], "the trash can of Beech");
        await ctx.ExpectSoonAsync("Order Ash Cedar Oak", "lists.editing: the trash can deletes its row");

        // The handle is a menu for the keyboard and screen readers.
        if (Named("Move").FirstOrDefault() is DropDownButton { Flyout: { } menu } first)
        {
            menu.ShowAt(first);
            await Task.Delay(300);
            await ctx.InvokePopupButtonAsync("Move Down");
            await ctx.ExpectSoonAsync("Order Cedar Ash Oak", "lists.editing: the handle's menu moves the row");
        }
        else ctx.Expect(false, "lists.editing: the handle should open a menu");
        await Task.Delay(300);

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "lists.editing: the harness window is not in the foreground, so the mouse was not used"); return; }
        var (from, to) = (ctx.BoundsOf(Named("Move")[0]), ctx.BoundsOfText("Oak")!.Value);
        await DragAsync(ctx, mouse, new(from.Left + from.Width / 2, from.Top + from.Height / 2), new(from.Left + from.Width / 2, to.Bottom + 2));
        await ctx.ExpectSoonAsync("Order Ash Oak Cedar", "lists.editing: the handle drags its row");
        await ctx.CaptureAsync("moved");
    }

    private static async Task DragAsync(HarnessContext ctx, HarnessMouse mouse, Windows.Foundation.Point from, Windows.Foundation.Point to)
    {
        await mouse.MoveAsync(from);
        await mouse.LeftAsync(down: true);
        await mouse.MoveAsync(new(from.X, from.Y + 6));
        for (var i = 1; i <= 5; i++) await mouse.MoveAsync(new(from.X + (to.X - from.X) * i / 5, from.Y + (to.Y - from.Y) * i / 5));
        await ctx.CaptureAsync("dragging");
        await mouse.LeftAsync(down: false);
        await Task.Delay(500);
    }

    /// <summary>FirstGesturesDemoView, with the mouse: what .highPriorityGesture takes from a button, and what it leaves to it.</summary>
    private static async Task CheckFirstGesturesAsync(HarnessContext ctx)
    {
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "gestures.high-priority: the harness window is not in the foreground, so the mouse was not used"); return; }
        string Said() => ctx.All().OfType<TextBlock>().First(t => t.Text.StartsWith("Did: ", StringComparison.Ordinal)).Text["Did: ".Length..];
        async Task ExpectAsync(string what, string text, string news, Func<Task> act)
        {
            var before = Said();
            var box = ctx.BoundsOfText(text)!.Value;
            await mouse.MoveAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
            await act();
            await Task.Delay(900); // a double click is waited for
            var said = Said()[before.Length..].TrimStart(',', ' ');
            ctx.Expect(said == news, $"gestures.high-priority: {what} should do '{news}', not '{said}'");
        }
        async Task ClickAsync(int milliseconds = 0)
        {
            await mouse.LeftAsync(down: true);
            await Task.Delay(milliseconds);
            await mouse.LeftAsync(down: false);
        }
        async Task DragAsync(string text, int distance)
        {
            var box = ctx.BoundsOfText(text)!.Value;
            await mouse.LeftAsync(down: true);
            for (var i = 1; i <= 5; i++) await mouse.MoveAsync(new(box.Left + box.Width / 2 + distance * i / 5.0, box.Top + box.Height / 2));
            await mouse.LeftAsync(down: false);
        }
        await ExpectAsync("a click", "Tapped", "tap", () => ClickAsync());
        await ExpectAsync("one click where two are the gesture", "Twice", "button twice", () => ClickAsync());
        await ExpectAsync("a double click", "Twice", "two taps", mouse.DoubleClickAsync);
        await ExpectAsync("a short press", "Held", "button held", () => ClickAsync());
        await ExpectAsync("a long press", "Held", "long press", () => ClickAsync(900));
        await ExpectAsync("a click where a drag is the gesture", "Dragged", "button dragged", () => ClickAsync());
        await ExpectAsync("a drag", "Dragged", "drag 80", () => DragAsync("Dragged", 80));
        await ExpectAsync("a drag that is too short", "Dragged", "", () => DragAsync("Dragged", 20));
        await ExpectAsync("a click on a view with a tap of its own", "Inner", "outer tap", () => ClickAsync());
        await ExpectAsync("a click where the gesture is off", "Off", "button off", () => ClickAsync());
        var spoken = Said();
        await ctx.InvokeButtonAsync("Tapped");
        await Task.Delay(300);
        ctx.Expect(Said() == spoken + ", button tapped", "gestures.high-priority: the keyboard and a screen reader still press the button");
    }

    /// <summary>
    /// EditKeysDemoView, whose window closes after this with text selected in the field that has the focus. WinUI
    /// crashed there, so the check is the program's exit code. A wrapper of the field that is still alive can hide the
    /// fault, hence the collections, and so can another window opened before.
    /// </summary>
    private static async Task CheckCloseSelectedAsync(HarnessContext ctx)
    {
        if (Identified(ctx, "field") is not TextBox field) { ctx.Expect(false, "scenes.close-selected: no field"); return; }
        field.Focus(FocusState.Programmatic);
        await Task.Delay(200);
        field.SelectAll();
        await Task.Delay(200);
        ctx.Expect(field.SelectedText == "word" && field.FocusState != FocusState.Unfocused, "scenes.close-selected: the field should have the focus and its text be selected");
        ctx.Window!.Closed += (_, _) =>
        {
            for (var i = 0; i < 3; i++) { GC.Collect(); GC.WaitForPendingFinalizers(); }
        };
    }

    /// <summary>EditKeysDemoView, with real keys: Ctrl+C and Ctrl+X are a focused text box's, and the app's elsewhere.</summary>
    private static async Task CheckEditKeysAsync(HarnessContext ctx)
    {
        foreach (var id in new[] { "field", "secret" })
        {
            if (Identified(ctx, id) is not Control field) { ctx.Expect(false, $"commands.edit-keys: no field '{id}'"); continue; }
            field.Focus(FocusState.Keyboard);
            await Task.Delay(200);
            if (field is TextBox box) box.Select(0, 0); // so nothing goes to the clipboard either
            await ctx.PressKeyAsync(Windows.System.VirtualKey.C, withControl: true);
            await ctx.PressKeyAsync(Windows.System.VirtualKey.X, withControl: true);
            await Task.Delay(200);
            ctx.ExpectText("Heard: nothing");
        }
        ctx.Expect((Identified(ctx, "field") as TextBox)?.Text == "word", "commands.edit-keys: the text should stay");
        ctx.Find<Button>(b => ctx.BoundsOfText("Elsewhere") is not null && VisualTreeDump.Walk(b).OfType<TextBlock>().Any(t => t.Text == "Elsewhere"))?.Focus(FocusState.Keyboard);
        await Task.Delay(200);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.C, withControl: true);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.X, withControl: true);
        await ctx.ExpectSoonAsync("Heard: copy cut", "commands.edit-keys: elsewhere the keys should be the app's");
    }

    /// <summary>SearchKeyDemoView, with real keys: Ctrl+F goes to the search field, or to the app's own command.</summary>
    private static async Task CheckSearchKeyAsync(HarnessContext ctx)
    {
        Button? Titled(string title) => ctx.Find<Button>(b => VisualTreeDump.Walk(b).OfType<TextBlock>().Any(t => t.Text == title));
        TextBox? Field() => ctx.Find<AutoSuggestBox>(_ => true) is { } box ? VisualTreeDump.Walk(box).OfType<TextBox>().FirstOrDefault() : null;
        bool IsInField() => Field() is { FocusState: not FocusState.Unfocused };
        async Task PressAsync()
        {
            Titled("Elsewhere")?.Focus(FocusState.Keyboard);
            await Task.Delay(200);
            ctx.Expect(!IsInField(), "commands.find: the field should not have the focus yet");
            await ctx.PressKeyAsync(Windows.System.VirtualKey.F, withControl: true);
            await Task.Delay(300);
        }
        await PressAsync();
        ctx.Expect(IsInField() && Field()!.SelectedText == "abc", $"commands.find: Ctrl+F should go to the search field and select its text (focus {IsInField()}, '{Field()?.SelectedText}')");
        ctx.Find<ToggleSwitch>(_ => true)!.IsOn = true;
        await Task.Delay(300);
        await PressAsync();
        ctx.ExpectText("Found 1");
        ctx.Expect(!IsInField(), "commands.find: the app's own Ctrl+F should come first");
        ctx.Find<ToggleSwitch>(_ => true)!.IsOn = false;
        await Task.Delay(300);
        await PressAsync();
        ctx.ExpectText("Found 1");
        ctx.Expect(IsInField(), "commands.find: without the app's own it should go to the field again");
    }

    /// <summary>PaintedPartsDemoView: gradients over the box of a part of a text.</summary>
    private static async Task CheckPaintedPartsAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("parts");
        foreach (var id in new[] { "linear", "radial", "angular", "around" })
        {
            if (Identified(ctx, id) is not { } text) { ctx.Expect(false, $"theme.gradient-part: no text '{id}'"); continue; }
            var target = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await target.RenderAsync(text);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await target.GetPixelsAsync());
            var row = target.PixelHeight * 6 / 10;
            // From left to right, what is in a color: its place and how much of it is red and blue. Mixed as people see them, those two have some green between them.
            var painted = Enumerable.Range(0, target.PixelWidth).Select(x => (X: x, At: (row * target.PixelWidth + x) * 4))
                .Where(p => pixels[p.At + 3] > 250 && pixels[p.At + 1] < 120 && pixels[p.At] + pixels[p.At + 2] > 200)
                .Select(p => (p.X, Red: pixels[p.At + 2] / 255.0, Blue: pixels[p.At] / 255.0)).ToList();
            var log = painted.Count == 0 ? "none" : $"{painted.Count} of {target.PixelWidth}, {painted[0]} to {painted[^1]}";
            if (id == "around")
            {
                var green = Enumerable.Range(0, target.PixelWidth).Where(x => pixels[(row * target.PixelWidth + x) * 4 + 1] > 240).ToList();
                ctx.Expect(painted.Count > target.PixelWidth / 3 && painted[0].Red > 0.9 && painted[^1].Blue > 0.8 && green.Count > 0 && green[0] > painted[0].X && green[^1] < painted[^1].X,
                    $"theme.gradient-part: a part with a color of its own should keep it, and the rest have the gradient of the text ({log}, {green.Count} green)");
                continue;
            }
            ctx.Expect(painted.Count > target.PixelWidth / 3 && painted[0].X > target.PixelWidth / 6, $"theme.gradient-part: only the part of '{id}' should have the gradient ({log})");
            if (painted.Count == 0) continue;
            if (id != "angular")
                ctx.Expect(painted[0].Red > 0.9 && painted[^1].Blue > 0.8, $"theme.gradient-part: '{id}' should go from red to blue over the part ({log})");
            else
                ctx.Expect(Math.Abs(painted[0].Red - 0.5) < 0.12 && painted[^1] is { Red: > 0.9 } or { Blue: > 0.9 }, $"theme.gradient-part: '{id}' should go around the middle of the part ({log})");
        }
    }

    /// <summary>TabDropsDemoView, with the mouse: a tab takes a drop, and another opens when something is held over it.</summary>
    private static async Task CheckTabDropsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("start");
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "motion.tab-drops: the harness window is not in the foreground, so the mouse was not used"); return; }
        Windows.Foundation.Point At(string text)
        {
            var box = ctx.BoundsOfText(text)!.Value;
            return new(box.Left + box.Width / 2, box.Top + box.Height / 2);
        }
        await DragAsync(ctx, mouse, At("Drag me"), At("Third"));
        await ctx.ExpectSoonAsync("Got a card, on one", "motion.tab-drops: a tab should take what is dropped on it, and not open");
        var (from, to) = (At("Drag me"), At("Second"));
        await mouse.MoveAsync(from);
        await mouse.LeftAsync(down: true);
        for (var i = 1; i <= 6; i++) await mouse.MoveAsync(new(from.X + (to.X - from.X) * i / 6, from.Y + (to.Y - from.Y) * i / 6));
        await Task.Delay(1200);
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Got a card, on two", "motion.tab-drops: a tab should open when something is held over it");
    }

    /// <summary>TepDragItemsDemoView, with the mouse: selected items go together, and the app hears of all of it.</summary>
    private static async Task CheckDragItemsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("start");
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "motion.drag-items: the harness window is not in the foreground, so the mouse was not used"); return; }
        Windows.Foundation.Point At(string text)
        {
            var box = ctx.BoundsOfText(text)!.Value;
            return new(box.Left + box.Width / 2, box.Top + box.Height / 2);
        }
        await DragAsync(ctx, mouse, At("Card 1"), At("Drop here"));
        await ctx.ExpectSoonAsync("Drag 1 dataTransferCompleted", "motion.drag-items: .onDragSessionUpdated should tell of the drag to its end");
        // The mouse stands on whole pixels.
        bool InTheMiddle(string before) => ctx.Find<TextBlock>(t => t.Text.StartsWith(before))?.Text is { } text
            && text[before.Length..].Split(' ').Select(double.Parse).ToArray() is [var x, var y] && Math.Abs(x - 150) < 2 && Math.Abs(y - 30) < 2;
        ctx.Expect(InTheMiddle("Got 1 and 3 at "), "motion.drag-items: the selected items should arrive together, and the place where they were dropped");
        ctx.Expect(InTheMiddle("Over "), "motion.drag-items: .onDropSessionUpdated should tell where the drag is");
        await DragAsync(ctx, mouse, At("Card 2"), At("Drop here"));
        ctx.ExpectText("Drag 1 dataTransferCompleted"); // its container has no such item
        await DragAsync(ctx, mouse, At("Card 3"), At("Not here"));
        await ctx.ExpectSoonAsync("Drag 2 cancelled", "motion.drag-items: a refused drop should end the drag as cancelled");
        ctx.ExpectText("Refused 0");
    }

    private const int WindowDrags = 3;

    /// <summary>TepRowDropsDemoView: drops beside a row or on it, and the line that shows where.</summary>
    private static async Task CheckRowDropsAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("start");
        // The nearest view around a text that takes drops, and the widget it stands for.
        (FrameworkElement Row, ulong Handle)? RowOf(string label)
        {
            ulong? handle = null;
            for (DependencyObject? at = ctx.TextBlockWith(label); at is not null; at = VisualTreeHelper.GetParent(at))
            {
                if (at is not FrameworkElement element) continue;
                handle ??= ctx.Renderer?.HandleOf(element) is { } h && ctx.Renderer.DropsOnRow(h) is not null ? h : null;
                if (handle is { } found && element.ReadLocalValue(UIElement.AllowDropProperty) is true) return (element, found);
            }
            return null;
        }
        if (RowOf("Row one") is not { } one || RowOf("Row two") is not { } two || RowOf("Plank one") is not { } plank)
        {
            ctx.Expect(false, "lists.insert: the rows should take drops");
            return;
        }
        ctx.Expect(one.Row.ActualWidth > ctx.BoundsOfText("Row one")!.Value.Width * 3, $"lists.insert: the whole width of a row should take drops, not {one.Row.ActualWidth:F0}");
        ctx.Expect(RowOf("Plank two") is null, "lists.insert: a row that takes no drops shouldn't");
        // lists.insert: on the upper half it goes before the row, on the lower half after it.
        foreach (var (row, part, expected) in new[] { (one, 0.2, "Got x at 0"), (one, 0.8, "Got x at 1"), (two, 0.8, "Got x at 2"), (plank, 0.5, "Got x on it") })
        {
            ctx.Renderer!.DeliverDrop(row.Handle, new[] { "x" }, 5, row.Row.ActualHeight * part);
            await ctx.ExpectSoonAsync(expected, $"lists.insert: a drop at {part:P0} of a row should say '{expected}'");
        }

        // motion.drag-preview: the app's own picture under the pointer, with its padding.
        ulong? DraggedBy(string label)
        {
            for (DependencyObject? at = ctx.TextBlockWith(label); at is not null; at = VisualTreeHelper.GetParent(at))
                if (at is FrameworkElement element && ctx.Renderer!.HandleOf(element) is { } h && ctx.Renderer.HasDragPayload(h)) return h;
            return null;
        }
        var picture = DraggedBy("Pictured") is { } pictured ? await ctx.Renderer!.DragPreviewOfAsync(pictured) : null;
        var points = ctx.Root.XamlRoot.RasterizationScale;
        ctx.Expect(picture is not null && Math.Abs(picture.PixelWidth - 140 * points) < 2 && Math.Abs(picture.PixelHeight - 60 * points) < 2,
            $"motion.drag-preview: the picture should be 140x60 points, not {picture?.PixelWidth}x{picture?.PixelHeight} pixels");
        if (picture is not null)
        {
            var buffer = new Windows.Storage.Streams.Buffer((uint)(picture.PixelWidth * picture.PixelHeight * 4));
            picture.CopyToBuffer(buffer);
            var bytes = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(buffer);
            var center = (picture.PixelHeight / 2 * picture.PixelWidth + picture.PixelWidth / 2) * 4;
            ctx.Expect(bytes[center + 2] > 180 && bytes[center + 1] < 110 && bytes[center + 3] == 255 && bytes[3] == 0,
                $"motion.drag-preview: it should be red with clear edges (middle {bytes[center + 2]},{bytes[center + 1]},{bytes[center]},{bytes[center + 3]}; corner {bytes[3]})");
        }
        ctx.Expect(DraggedBy("Chip") is { } plain && await ctx.Renderer!.DragPreviewOfAsync(plain) is null, "motion.drag-preview: without one, the view itself is shown");

        // containers.arrangement: an empty part of the view in front lets a click through to the one behind.
        var behind = ctx.TextBlockWith("Behind")!;
        var middle = behind.TransformToVisual(null).TransformPoint(new(behind.ActualWidth / 2, behind.ActualHeight / 2));
        var top = VisualTreeHelper.FindElementsInHostCoordinates(middle, behind.XamlRoot.Content).FirstOrDefault();
        ctx.Expect(ReferenceEquals(top, behind), $"containers.arrangement: a click on an empty part should reach the view behind, not {top?.GetType().Name}");

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "lists.insert: the harness window is not in the foreground, so the mouse was not used"); return; }
        Windows.Foundation.Point At(FrameworkElement row, double part)
        {
            var box = ctx.BoundsOf(row);
            return new(box.Left + 60, box.Top + box.Height * part);
        }
        float? Line(FrameworkElement row) => (Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementChildVisual(row) as Microsoft.UI.Composition.SpriteVisual)?.Offset.Y;
        var chip = ctx.BoundsOfText("Chip")!.Value;
        var from = new Windows.Foundation.Point(chip.Left + chip.Width / 2, chip.Top + chip.Height / 2);
        await mouse.MoveAsync(from);
        await mouse.LeftAsync(down: true);
        for (var i = 1; i <= 4; i++) await mouse.MoveAsync(new(from.X, from.Y + 3 * i));
        await mouse.MoveAsync(At(one.Row, 0.25));
        await Task.Delay(300);
        ctx.Expect(Line(one.Row) == 0, $"lists.insert: over its upper half, a line should be at the top of the row ({Line(one.Row)})");
        await mouse.MoveAsync(At(one.Row, 0.75));
        await Task.Delay(300);
        ctx.Expect(Line(one.Row) > one.Row.ActualHeight - 4, $"lists.insert: over its lower half, at the bottom ({Line(one.Row)})");
        await ctx.CaptureAsync("dragging");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Got chip at 1", "lists.insert: the text should arrive at the place of the line");
        ctx.Expect(Line(one.Row) is null, "lists.insert: the line should go with the drag");

        // motion.drag-preview: a drag that shows the app's red picture around the pointer.
        var drawn = ctx.BoundsOfText("Pictured")!.Value;
        from = new(drawn.Left + drawn.Width / 2, drawn.Top + drawn.Height / 2);
        await mouse.MoveAsync(from);
        await mouse.LeftAsync(down: true);
        for (var i = 1; i <= 4; i++) await mouse.MoveAsync(new(from.X, from.Y + 3 * i));
        var over = At(two.Row, 0.75);
        await mouse.MoveAsync(over);
        await Task.Delay(300);
        var seen = await mouse.ColorAtAsync(new(over.X - 30, over.Y - 8));
        ctx.Expect(seen.R > seen.G + 60 && seen.R > seen.B + 60, $"motion.drag-preview: the red picture should be around the pointer, not {seen}");
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Got pictured at 2", "motion.drag-preview: what has a preview should arrive too");

        // motion.spring-loading: a button is pressed by holding something over it, not by passing over it or letting go there.
        var hold = ctx.BoundsOfText("Hold here")!.Value;
        var onButton = new Windows.Foundation.Point(hold.Left + hold.Width / 2, hold.Top + hold.Height / 2);
        from = new(chip.Left + chip.Width / 2, chip.Top + chip.Height / 2);
        await mouse.MoveAsync(from);
        await mouse.LeftAsync(down: true);
        for (var i = 1; i <= 4; i++) await mouse.MoveAsync(new(from.X, from.Y + 3 * i));
        await mouse.MoveAsync(onButton);
        await mouse.MoveAsync(At(one.Row, 0.75));
        await Task.Delay(1000);
        ctx.Expect(ctx.TextBlockWith("Presses 0") is not null, "motion.spring-loading: passing over the button shouldn't press it");
        await mouse.MoveAsync(onButton);
        await ctx.ExpectSoonAsync("Presses 1", "motion.spring-loading: holding something over the button should press it");
        await Task.Delay(1000);
        ctx.Expect(ctx.TextBlockWith("Presses 1") is not null, "motion.spring-loading: once");
        await mouse.LeftAsync(down: false);
        await Task.Delay(300);
        ctx.Expect(ctx.TextBlockWith("Presses 1") is not null && ctx.TextBlockWith("Got pictured at 2") is not null, "motion.spring-loading: the button takes no drop");

        // scenes.window-drag: a view that moves its window, each time, and only until the button is up.
        var window = ctx.Window.AppWindow;
        for (var time = 1; time <= WindowDrags; time++)
        {
            var (was, grip) = (window.Position, ctx.BoundsOfText("Move me")!.Value);
            var start = new Windows.Foundation.Point(grip.Left + grip.Width / 2, grip.Top + grip.Height / 2);
            await mouse.MoveAsync(start);
            NativeInput.GetCursorPos(out var pressed);
            await mouse.LeftAsync(down: true);
            for (var i = 1; i <= 4; i++)
            {
                // The point is one of the window, which moves along.
                var scale = ctx.Window.Content.XamlRoot.RasterizationScale;
                await mouse.MoveAsync(new(start.X + 8 * i - (window.Position.X - was.X) / scale, start.Y + 8 * i - (window.Position.Y - was.Y) / scale));
            }
            NativeInput.GetCursorPos(out var released);
            await mouse.LeftAsync(down: false);
            var (x, y) = (window.Position.X - was.X, window.Position.Y - was.Y);
            // It begins a few points after the press, when the drag is known to be one.
            var (offX, offY) = (released.X - pressed.X - x, released.Y - pressed.Y - y);
            ctx.Expect(x > 0 && y > 0 && offX is >= 0 and <= 20 && offY is >= 0 and <= 20,
                $"scenes.window-drag: drag {time} moved the window by {x},{y}, and the mouse by {released.X - pressed.X},{released.Y - pressed.Y} ({(ctx.Window as TepWinUIWindow)?.MoveReport})");
            var there = window.Position;
            await mouse.MoveAsync(new(start.X + 30, start.Y + 30));
            ctx.Expect(window.Position == there, $"scenes.window-drag: after drag {time} the window should stay when the button is up ({(ctx.Window as TepWinUIWindow)?.MoveReport})");
            window.Move(was);
            await Task.Delay(100);
        }

        // A maximized one gets its own size back, and stays under the mouse.
        var presenter = (Microsoft.UI.Windowing.OverlappedPresenter)window.Presenter;
        var size = window.Size;
        presenter.Maximize();
        await Task.Delay(500);
        var wide = ctx.BoundsOfText("Move me")!.Value;
        var onGrip = new Windows.Foundation.Point(wide.Left + wide.Width / 2, wide.Top + wide.Height / 2);
        await mouse.MoveAsync(onGrip);
        await mouse.LeftAsync(down: true);
        await mouse.MoveAsync(new(onGrip.X + 8, onGrip.Y + 8));
        await Task.Delay(300);
        NativeInput.GetCursorPos(out var at);
        ctx.Expect(presenter.State == Microsoft.UI.Windowing.OverlappedPresenterState.Restored && window.Size == size, $"scenes.window-drag: a maximized window should get its size back ({presenter.State}, {(ctx.Window as TepWinUIWindow)?.MoveReport})");
        ctx.Expect(at.X >= window.Position.X && at.X <= window.Position.X + window.Size.Width && at.Y >= window.Position.Y && at.Y <= window.Position.Y + window.Size.Height, "scenes.window-drag: the restored window should be under the mouse");
        await mouse.LeftAsync(down: false);
    }

    /// <summary>TepPagesDemoView: the native dots under pages, and a text editor without its box.</summary>
    private static async Task CheckPagesAsync(HarnessContext ctx)
    {
        TextBox? Editor(string text) => ctx.Find<TextBox>(b => b.Text == text);
        // What the template paints behind the text, 0 for nothing.
        byte Painted(string text) =>
            ctx.Find<Border>(b => b.Name == "BorderElement" && ReferenceEquals(VisualTreeHelper.GetParent(VisualTreeHelper.GetParent(b)), Editor(text)))?.Background is SolidColorBrush brush ? brush.Color.A : (byte)0;
        ctx.Expect(Painted("A framed note") > 0, "styles.text-editor: an editor should have a background");
        ctx.Expect(Editor("A bare note") is { BorderThickness: { Left: 0, Bottom: 0 } } && Painted("A bare note") == 77, "styles.text-editor: .scrollContentBackground(.hidden) should leave no box, and only the app's background");
        ctx.Expect(Painted("A plain note") == 0, "styles.text-editor: a plain editor should have no background");
        foreach (var state in new[] { "PointerOver", "Focused", "Normal" })
        {
            VisualStateManager.GoToState(Editor("A bare note"), state, false);
            ctx.Expect(Painted("A bare note") == 77, $"styles.text-editor: the app's background should stay in the state {state} (was {Painted("A bare note")})");
        }
        await ctx.CaptureAsync("start");
        PipsPager? Dots(string page)
        {
            DependencyObject? at = ctx.TextBlockWith(page);
            while (at is not null and not TepPageHost) at = Microsoft.UI.Xaml.Media.VisualTreeHelper.GetParent(at);
            return at is TepPageHost host ? ((Border)host.Children[1]).Child as PipsPager : null;
        }
        static bool Shows(FrameworkElement? element) => element is { Parent: Border { Visibility: Visibility.Visible } };
        static bool HasBackground(FrameworkElement? element) => element is { Parent: Border { Background: not null } };

        var dots = Dots("Page one");
        ctx.Expect(Shows(dots) && dots!.NumberOfPages == 3 && dots.SelectedPageIndex == 0, "styles.page-dots: three pages should have three dots, with the first chosen");
        ctx.Expect(HasBackground(dots), "styles.page-dots: .indexViewStyle(.page(backgroundDisplayMode: .always)) should put a background behind the dots");
        ctx.Expect(ctx.TextBlockWith("Page two") is null, "styles.page-dots: only the chosen page should show");
        var bare = Dots("Bare two");
        ctx.Expect(bare is not null && !Shows(bare), "styles.page-dots: with .never there should be no dots");
        if (dots is null) return;

        dots.SelectedPageIndex = 1; // as a press on the second dot does
        await ctx.ExpectSoonAsync("On page 1", "styles.page-dots: a dot should choose its page");
        ctx.Expect(ctx.TextBlockWith("Page two") is not null && ctx.TextBlockWith("Page one") is null, "styles.page-dots: the page of the dot should show");
        await ctx.InvokeButtonAsync("Last page");
        await ctx.ExpectSoonAsync("On page 2", "styles.page-dots: the app should choose a page too");
        ctx.Expect(dots.SelectedPageIndex == 2 && ReferenceEquals(Dots("Page three"), dots), "styles.page-dots: the dots should follow the app");
        await ctx.InvokeButtonAsync("Other bare page");
        await ctx.ExpectSoonAsync("Bare one", "styles.page-dots: a page without dots should change too");

        ctx.Expect(Editor("A plain note") is { AcceptsReturn: true, BorderThickness: { Left: 0, Bottom: 0 } }, "styles.text-editor: a plain editor should have no border");
        ctx.Expect(Editor("A bare note") is { BorderThickness: { Left: > 0 } }, "styles.text-editor: .visible should bring the box back");
        ctx.Expect(Editor("A framed note") is { AcceptsReturn: true, BorderThickness: { Left: > 0 } }, "styles.text-editor: any other editor keeps its box");
        await ctx.CaptureAsync("end");
    }

    private static async Task CheckStylesAsync(HarnessContext ctx)
    {
        // styles.button-height: bordered buttons are one height whatever is in them; plain ones hug.
        foreach (var name in new[] { "Icon only", "Small text", "Text" })
        {
            var button = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == name);
            ctx.Expect(button is not null && Math.Abs(button.ActualHeight - 32) <= 0.7, $"styles.button-height: '{name}' should be 32 high (was {button?.ActualHeight:F1})");
        }
        var hugging = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Plain icon");
        ctx.Expect(hugging is { ActualHeight: > 0 and < 28 }, $"styles.button-height: a plain button should hug its icon (was {hugging?.ActualHeight:F1})");
        var low = ctx.TepElements().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Low");
        ctx.Expect(low is not null && Math.Abs(low.ActualHeight - 24) <= 0.7, $"styles.button-height: .frame(height: 24) should win (was {low?.ActualHeight:F1})");

        ctx.Expect(hugging?.Content is FontIcon { FontSize: 16 }, "symbols.size: a symbol with no font should be 16, to go with body text");

        // styles.menu-prominent: a prominent Menu is filled with the accent color, as a prominent button is, and keeps its arrow.
        var mainMenu = ctx.Find<DropDownButton>(b => VisualTreeDump.TextOf(b) == "Main");
        ctx.Expect(mainMenu is not null, "styles.menu-prominent: the menu is missing");
        if (mainMenu is not null)
        {
            static Windows.UI.Color? ColorOf(object? brush) => (brush as SolidColorBrush)?.Color;
            var twin = new Button { Content = "Main", Style = (Style)Application.Current.Resources["AccentButtonStyle"] };
            var row = (Panel)VisualTreeHelper.GetParent(mainMenu);
            row.Children.Add(twin);
            row.UpdateLayout();
            var (fill, label) = (ColorOf(twin.Background), ColorOf(twin.Foreground));
            row.Children.Remove(twin);
            ctx.Expect(fill is not null && ColorOf(mainMenu.Background) == fill, $"styles.menu-prominent: it should be filled with {fill} (was {ColorOf(mainMenu.Background)})");
            ctx.Expect(label is not null && ColorOf(mainMenu.Foreground) == label, $"styles.menu-prominent: its label should be {label} (was {ColorOf(mainMenu.Foreground)})");
            var arrow = VisualTreeDump.Walk(mainMenu).OfType<FrameworkElement>().FirstOrDefault(e => e.Name is "ChevronIcon");
            ctx.Expect(arrow is { ActualWidth: > 0 }, "styles.menu-prominent: the arrow is missing");
            ctx.Expect(mainMenu.Resources.TryGetValue("ButtonBackgroundPointerOver", out var over) && over is SolidColorBrush hovered && hovered.Color.A > 0 && (hovered.Color, hovered.Opacity) != (fill, 1.0), "styles.menu-prominent: it should stay filled, a little fainter, under the pointer");
        }

        // styles.link-label: a link shows its own label, not its address, and is named by it.
        var link = ctx.TepElements().OfType<HyperlinkButton>().FirstOrDefault();
        ctx.Expect(link is { Content: UIElement } && ctx.TextBlockWith("Our site") is not null
                && ctx.TextBlockWith("https://example.com/site") is null
                && Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(link) == "Our site",
            $"styles.link-label: the link should show and be named 'Our site' (named '{(link is null ? "no link" : Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(link))}')");

        // styles.link-bordered: a link in a bordered style is a push button, as high as the others.
        var bordered = ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Our terms" || b.Content is "Our terms" || VisualTreeDump.TextOf(b) == "Our terms");
        ctx.Expect(bordered is { ActualHeight: > 31 and < 33, BorderThickness.Left: > 0, Padding.Left: > 0 },
            $"styles.link-bordered: the link should be a push button (was {bordered?.ActualHeight:F1} high, border {bordered?.BorderThickness.Left}, padding {bordered?.Padding.Left})");

        // styles.minimum-scale: a line gets smaller to fit its frame, no smaller than its limit, and one that fits stays.
        (double Scale, double Width, bool Cut) Line(string text) => ctx.TextBlockWith(text) is { } line
            ? (line.TransformToVisual(ctx.Root).TransformBounds(new Windows.Foundation.Rect(0, 0, 100, 1)).Width / 100, ctx.BoundsOf(line).Width, line.IsTextTrimmed)
            : default;
        var (shrunk, smallest, whole) = (Line("A bit too wide"), Line("Wide even at half its size"), Line("Fits"));
        ctx.Expect(shrunk is { Scale: > 0.5 and < 1, Width: > 68 and < 70.7, Cut: false }, $"styles.minimum-scale: a line should shrink to its frame (was {shrunk})");
        ctx.Expect(smallest is { Scale: 0.5, Width: < 70.7, Cut: true }, $"styles.minimum-scale: a line should stop at its limit and be cut (was {smallest})");
        var shadow = ctx.TepElements().OfType<Canvas>()
            .Select(c => Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementChildVisual(c)).OfType<Microsoft.UI.Composition.SpriteVisual>()
            .FirstOrDefault(v => v is { IsVisible: true, Shadow: not null });
        ctx.Expect(shadow is not null && Math.Abs(shadow.Size.X - shrunk.Width) < 1, $"styles.minimum-scale: a line's shadow should shrink with it (was {shadow?.Size.X} wide)");
        ctx.Expect(whole is { Scale: 1, Width: > 10 and < 50, Cut: false }, $"styles.minimum-scale: a line that fits should stay (was {whole})");

        // styles.field-height: a one-line field and a button in a row are one height.
        var field = ctx.TepElements().OfType<TextBox>().FirstOrDefault(t => t.PlaceholderText == "Rounded field");
        ctx.Expect(field is not null && Math.Abs(field.ActualHeight - 32) <= 0.7, $"styles.field-height: a field should be 32 high (was {field?.ActualHeight:F1})");

        // styles.picker-segmented-edge: the first label starts where the picker does.
        var first = ctx.Find<TepSelectorBar>(_ => true) is { } edgeHost
            ? VisualTreeDump.Walk(edgeHost).OfType<TextBlock>().FirstOrDefault(t => t.Text == "S")?.TransformToVisual(edgeHost).TransformPoint(new Windows.Foundation.Point(0, 0)).X
            : null;
        ctx.Expect(first is double x && Math.Abs(x) <= 1, $"styles.picker-segmented-edge: 'S' should start at the picker's edge (was {first:F1})");

        // styles.picker-segmented: a SelectorBar with the options, selecting one updates the binding.
        var segmentedHost = ctx.Find<TepSelectorBar>(_ => true);
        var segmented = segmentedHost?.Bar;
        ctx.Expect(segmented is not null && segmented.Items.Select(i => i.Text).SequenceEqual(new[] { "S", "M", "L" }) && segmented.SelectedItem == segmented.Items[1],
            "styles.picker-segmented: .segmented should be a SelectorBar S/M/L with M selected");
        if (segmented is not null)
        {
            segmented.SelectedItem = segmented.Items[2];
            await Task.Delay(300);
            ctx.Expect(ctx.TextBlockWith("Size: 2 Flavor: 0") is not null, "styles.picker-segmented: choosing L should update the selection");

            // styles.picker-segmented-overflow: what does not fit is in the More menu, the selection never is.
            segmentedHost!.MaxWidth = 66;   // S, M and L are about 76 across
            await Task.Delay(300);
            var menu = (segmentedHost.More.Flyout as MenuFlyout)?.Items.OfType<MenuFlyoutItem>().Select(i => i.Text).ToList();
            ctx.Expect(segmented.Items.Select(i => i.Text).SequenceEqual(new[] { "L" }) && segmented.SelectedItem == segmented.Items[0]
                    && menu is not null && menu.SequenceEqual(new[] { "S", "M" }),
                $"styles.picker-segmented-overflow: a narrow picker should show L with S and M under More (shown [{string.Join(", ", segmented.Items.Select(i => i.Text))}], menu [{string.Join(", ", menu ?? new List<string>())}], width {segmentedHost.ActualWidth:0}, More {segmentedHost.More.DesiredSize.Width:0})");
            await ctx.CaptureAsync("styles-overflow");
            segmentedHost.MaxWidth = double.PositiveInfinity;
            await Task.Delay(300);
            ctx.Expect(segmented.Items.Count == 3 && segmented.SelectedItem == segmented.Items[2] && ctx.TextBlockWith("Size: 2 Flavor: 0") is not null,
                "styles.picker-segmented-overflow: with room again every option should return, the selection unchanged");
        }

        // styles.picker-segmented-picture: a symbol for an option that is only that, called by its name.
        TepSelectorBar? PickerNamed(string name) => ctx.TepElements().OfType<TepSelectorBar>()
            .FirstOrDefault(p => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(p.Bar) == name);
        static string Shown(SelectorBarItem item) => item.Icon is FontIcon icon
            ? $"[{icon.Glyph}]{FrameworkElementAutomationPeer.CreatePeerForElement(item)?.GetName()}" : item.Text;
        if (PickerNamed("Layout") is { } layout && PickerNamed("Mixed") is { } mixed)
        {
            var (table, liked) = (layout.Bar.Items.Select(Shown).ToList(), mixed.Bar.Items.Select(Shown).ToList());
            ctx.Expect(table.Count == 2 && table[0].EndsWith("]Table") && table[1].EndsWith("]Lines"),
                $"styles.picker-segmented-picture: both symbols should fit in 70 points and be called Table and Lines ({string.Join(", ", table)})");
            var widths = layout.Bar.Items.Select(i => i.ActualWidth).ToList();
            ctx.Expect(widths.All(w => Math.Abs(w - 40) <= 1), $"styles.picker-segmented-picture: a symbol's segment is taken to be 40 wide (was {string.Join(", ", widths)})");
            ctx.Expect(liked is ["All", var star, "Odd"] && star.EndsWith("]Liked"),
                $"styles.picker-segmented-picture: a text, a symbol, and the name of an unknown symbol ({string.Join(", ", liked)})");
            foreach (var narrow in new[] { 55, 45 }) // both less than a symbol and More, with another limit
            {
                layout.MaxWidth = narrow;
                await Task.Delay(300);
            }
            var glyph = layout.Bar.Items.Count == 1 ? VisualTreeDump.Walk(layout.Bar.Items[0]).OfType<TextBlock>().FirstOrDefault(t => t.ActualWidth > 0) : null;
            ctx.Expect(glyph is { TextTrimming: TextTrimming.None } && double.IsInfinity(glyph.MaxWidth), $"styles.picker-segmented-picture: a symbol should never be shortened ({layout.Bar.Items.Count} shown, at most {glyph?.MaxWidth} wide)");
            layout.MaxWidth = double.PositiveInfinity;
            await Task.Delay(300);
            layout.Bar.SelectedItem = layout.Bar.Items[1];
            await ctx.ExpectSoonAsync("Lines 0", "styles.picker-segmented-picture: choosing the second should update the selection");
            await Task.Delay(300);
            ctx.Expect(mixed.Bar.Items.Count == 3 && Shown(mixed.Bar.Items[1]) != liked[1], "styles.picker-segmented-picture: another symbol of the same name should be shown");
            mixed.MaxWidth = 100;
            await Task.Delay(300);
            ctx.Expect((mixed.More.Flyout as MenuFlyout)?.Items.OfType<MenuFlyoutItem>().Any(i => i.Text == "Liked" && i.Icon is FontIcon) == true,
                "styles.picker-segmented-picture: under More it should have its symbol and its name");
            mixed.MaxWidth = double.PositiveInfinity;
            await Task.Delay(300);
        }
        else ctx.Expect(false, "styles.picker-segmented-picture: two pickers with symbols expected");

        // styles.picker-segmented-narrow: an option too long for the place beside More ends in an ellipsis.
        if (PickerNamed("Way") is { Bar.Items: [{ Text: "Learning by heart" } only] } way)
        {
            var title = VisualTreeDump.Walk(only).OfType<TextBlock>().FirstOrDefault(t => t.Text == only.Text);
            var right = title is null ? double.NaN : ctx.BoundsOf(title).Right;
            ctx.Expect(title is { IsTextTrimmed: true, ActualWidth: > 20 } && right <= ctx.BoundsOf(way.More).Left + 1 && ctx.BoundsOf(way.More).Right <= ctx.BoundsOf(way).Right + 13,
                $"styles.picker-segmented-narrow: the option should end in an ellipsis before More (trimmed {title?.IsTextTrimmed}, ends at {right}, More from {ctx.BoundsOf(way.More).Left} to {ctx.BoundsOf(way.More).Right}, the picker ends at {ctx.BoundsOf(way).Right})");
            ctx.Expect(ToolTipService.GetToolTip(only) as string == only.Text, "styles.picker-segmented-narrow: a tooltip should have the whole name");
            ctx.Expect((way.More.Flyout as MenuFlyout)?.Items.OfType<MenuFlyoutItem>().Select(i => i.Text).SequenceEqual(new[] { "Practice" }) == true,
                "styles.picker-segmented-narrow: the other option should be under More");
        }
        else ctx.Expect(false, $"styles.picker-segmented-narrow: the picker should show only 'Learning by heart' ({string.Join(", ", PickerNamed("Way")?.Bar.Items.Select(Shown) ?? [])})");

        // styles.picker-inline: radio buttons under the label.
        var radios = ctx.Find<RadioButtons>(_ => true);
        var shownRadios = radios is null ? new List<string>() : Descendants(radios).OfType<RadioButton>().Where(r => r.ActualHeight > 0).Select(r => r.Content?.ToString() ?? "").ToList();
        ctx.Expect(radios is { Header: "Flavor", SelectedIndex: 0 } && shownRadios.SequenceEqual(new[] { "Vanilla", "Mint" }),
            $"styles.picker-inline: .inline should be RadioButtons 'Flavor' showing Vanilla (selected) and Mint (header {radios?.Header}, index {radios?.SelectedIndex}, shown [{string.Join(", ", shownRadios)}])");
        if (radios is not null)
        {
            radios.SelectedIndex = 1;
            await Task.Delay(300);
            ctx.Expect(ctx.TextBlockWith("Size: 2 Flavor: 1") is not null, "styles.picker-inline: choosing Mint should update the selection");
        }

        // styles.textfield: .plain has no box or border; .roundedBorder keeps the Fluent box.
        var boxes = ctx.TepElements().OfType<TextBox>().ToList();
        var plainBox = boxes.FirstOrDefault(b => b.PlaceholderText == "Plain field");
        var roundBox = boxes.FirstOrDefault(b => b.PlaceholderText == "Rounded field");
        ctx.Expect(plainBox is { BorderThickness.Bottom: 0 } && plainBox.Resources.ContainsKey("TextControlBackground"),
            "styles.textfield: .plain should have no border or background");
        ctx.Expect(roundBox is not null && roundBox.BorderThickness.Bottom > 0, "styles.textfield: .roundedBorder should keep its border");

        // styles.tint: the toggle's accent (on fill) is the tint.
        var toggle = ctx.Find<ToggleSwitch>(_ => true);
        // The switch's on track as drawn by its template (SwitchKnobBounds).
        static IEnumerable<DependencyObject> Descendants(DependencyObject root)
        {
            for (var i = 0; i < VisualTreeHelper.GetChildrenCount(root); i++)
            {
                var c = VisualTreeHelper.GetChild(root, i);
                yield return c;
                foreach (var d in Descendants(c)) yield return d;
            }
        }
        var knob = toggle is null ? null : Descendants(toggle).OfType<Microsoft.UI.Xaml.Shapes.Rectangle>().FirstOrDefault(r => r.Name == "SwitchKnobBounds");
        var tint = (knob?.Fill as SolidColorBrush)?.Color;
        ctx.Expect(tint is { R: > 200, G: > 80 and < 200, B: < 80 },
            $"styles.tint: .tint(.orange) should make the switch's on fill orange (was {tint?.ToString() ?? "unset"})");

        // styles.list-inset: rows on a rounded card.
        var drafts = ctx.TextBlockWith("Drafts");
        var card = drafts is null ? null : FindAncestor<StackPanel>(drafts, p => p.CornerRadius.TopLeft == 8 && p.Background is not null);
        ctx.Expect(card is not null && ctx.BoundsOfText("Drafts") is { Height: > 0 } d && ctx.BoundsOf(card).Bottom >= d.Bottom,
            "styles.list-inset: .inset should draw the (visible) rows on a rounded card");

        // styles.badge: a row's badge sits at its trailing edge; a tab's badge is on its tab.
        var badge = ctx.TepElements().OfType<InfoBadge>().FirstOrDefault(b => b.Value == 3);
        var inbox = ctx.BoundsOfText("Inbox");
        ctx.Expect(badge is not null && inbox is { } ib && ctx.BoundsOf(badge).Left > ib.Right && card is not null && ctx.BoundsOf(badge).Right <= ctx.BoundsOf(card).Right,
            "styles.badge: Text(\"Inbox\").badge(3) should show a 3 at the row's trailing edge");
        var tab = ctx.Find<NavigationViewItem>(i => i.Content as string == "Controls");
        ctx.Expect(tab?.InfoBadge is { Value: 2 }, "styles.badge: the Controls tab should carry a badge of 2");

        // styles.image-mode: named image, resizable, fit vs fill.
        var images = ctx.TepElements().OfType<Microsoft.UI.Xaml.Controls.Image>().ToList();
        ctx.Expect(images.Count == 2 && images.All(i => i.Source is not null), $"styles.image-mode: both Image(\"tepui-sample\") views should load (found {images.Count})");
        ctx.Expect(images.Any(i => i.Stretch == Stretch.Uniform) && images.Any(i => i.Stretch == Stretch.UniformToFill),
            "styles.image-mode: .fit should be Uniform and .fill UniformToFill");
        foreach (var img in images)
        {
            // The frame is 80x60 in layout; .fit draws inside it, .fill covers it (and, unclipped, beyond).
            var slot = Microsoft.UI.Xaml.Controls.Primitives.LayoutInformation.GetLayoutSlot(img);
            var b = ctx.BoundsOf(img);
            ctx.Expect(Math.Abs(slot.Width - 80) <= 1 && Math.Abs(slot.Height - 60) <= 1, $"styles.image-mode: each image should take an 80x60 frame ({slot.Width:F0}x{slot.Height:F0})");
            ctx.Expect(img.Stretch == Stretch.Uniform ? b.Width <= 81 && b.Height <= 61 : b.Width >= 79 && b.Height >= 59,
                $"styles.image-mode: {img.Stretch} drew {b.Width:F0}x{b.Height:F0}");
        }
        await ctx.CaptureAsync("styles");
    }

    private static T? FindAncestor<T>(DependencyObject start, Func<T, bool> predicate) where T : DependencyObject
    {
        for (var d = VisualTreeHelper.GetParent(start); d is not null; d = VisualTreeHelper.GetParent(d))
        {
            if (d is T t && predicate(t)) return t;
        }
        return null;
    }

    /// <summary>
    /// TepPresentationDemoView: alert, confirmationDialog, sheet and popover show as a
    /// ContentDialog / Flyout (not inline), their buttons run Swift actions, and native dismissal
    /// (Escape, light dismiss) flips the Swift binding back (docs/conformance/presentations.md).
    /// </summary>
    [DllImport("TepApp", CallingConvention = CallingConvention.Cdecl)]
    private static extern ulong tepui_demo_create_winui_appalerts_session();

    /// <summary>TepAppAlertsDemoApp: an alert that code shows while a sheet is open.</summary>
    private static async Task CheckAppAlertsAsync(HarnessContext ctx)
    {
        async Task ExpectTopAsync(string? title, string message)
        {
            for (var i = 0; i < 40 && ctx.OpenDialog()?.Title as string != title; i++) await Task.Delay(50);
            ctx.Expect(ctx.OpenDialog()?.Title as string == title, $"present.app-alert: {message}, not '{ctx.OpenDialog()?.Title}'");
        }
        await ctx.InvokeButtonAsync("Show sheet");
        await Task.Delay(500);
        var sheet = ctx.OpenDialog();
        ctx.Expect(sheet is not null && ctx.PopupHasText("Not asked"), "present.app-alert: the sheet should be open");

        // One that a view outside of the sheet shows waits for it.
        await ctx.InvokePopupButtonAsync("Ask outside");
        await Task.Delay(500);
        ctx.Expect(!ctx.PopupHasText("From the window"), "present.app-alert: an alert of a view outside of the sheet should wait until it is closed");

        await ctx.InvokePopupButtonAsync("Ask");
        await ExpectTopAsync("Replace the file?", "an NSAlert should be above the open sheet");
        await ctx.CaptureAsync("over-sheet");
        await ctx.InvokePopupButtonAsync("Replace");
        await Task.Delay(500);
        ctx.Expect(ReferenceEquals(ctx.OpenDialog(), sheet) && ctx.PopupHasText("Replaced"), "present.app-alert: the sheet should be there with the answer");
        var focused = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(sheet!.XamlRoot) as DependencyObject;
        while (focused is not null && !ReferenceEquals(focused, sheet)) focused = VisualTreeHelper.GetParent(focused);
        ctx.Expect(focused is not null, "present.app-alert: the sheet should have the keyboard again");
        await ctx.InvokePopupButtonAsync("Done");
        await ExpectTopAsync("From the window", "the alert that waited should follow the sheet");
        await ctx.InvokePopupButtonAsync("OK");
        await ExpectTopAsync(null, "nothing should be open");
    }

    private static async Task CheckPresentationAsync(HarnessContext ctx)
    {
        // present.*: nothing presented is rendered inline in the window.
        foreach (var text in new[] { "Delete item?", "Sheet body", "Popover body", "Choose a color" })
        {
            ctx.Expect(!ctx.HasText(text), $"'{text}' should not be in the window before it is presented");
        }

        // present.alert.actions: title, message, role-mapped buttons; the action runs and dismisses.
        await ctx.InvokeButtonAsync("Show Alert");
        await Task.Delay(500);
        var alert = ctx.OpenDialog();
        ctx.Expect(alert is not null, "alert: a ContentDialog should open");
        if (alert is not null)
        {
            ctx.Expect(alert.Title as string == "Delete item?", $"alert: title should be 'Delete item?' (was '{alert.Title}')");
            ctx.Expect(ctx.PopupHasText("This cannot be undone."), "alert: message should show");
            ctx.Expect(alert.PrimaryButtonText == "Delete" && alert.CloseButtonText == "Cancel",
                $"alert: buttons should be Delete / Cancel (were '{alert.PrimaryButtonText}' / '{alert.CloseButtonText}')");
            ctx.Expect(alert.DefaultButton == ContentDialogButton.None, "alert: a destructive action should not be the default button");
            await ctx.CaptureAsync("alert");
            await ctx.InvokePopupButtonAsync("Delete");
            await Task.Delay(500);
            ctx.ExpectText("Status: deleted");
            ctx.Expect(ctx.OpenDialog() is null, "alert: should close after its action");
        }

        // present.alert.escape: Escape closes the alert without running an action, and it can reopen.
        await ctx.InvokeButtonAsync("Show Alert");
        await Task.Delay(500);
        ctx.OpenDialog()?.Hide();
        await Task.Delay(500);
        ctx.ExpectText("Status: deleted");
        await ctx.InvokeButtonAsync("Show Alert");
        await Task.Delay(500);
        ctx.Expect(ctx.OpenDialog() is not null, "alert: should reopen after an Escape dismissal (binding was reset)");
        await ctx.InvokePopupButtonAsync("Cancel");
        await Task.Delay(500);
        ctx.ExpectText("Status: kept");

        // present.confirmation.many-choices: more than two actions become a column of buttons.
        await ctx.InvokeButtonAsync("Pick Color");
        await Task.Delay(500);
        var dialog = ctx.OpenDialog();
        ctx.Expect(dialog?.Title as string == "Choose a color", "confirmationDialog: should open titled 'Choose a color'");
        ctx.Expect(dialog?.CloseButtonText == "Cancel", "confirmationDialog: Cancel should be the close button");
        await ctx.CaptureAsync("confirmation");
        await ctx.InvokePopupButtonAsync("Green");
        await Task.Delay(500);
        ctx.ExpectText("Status: Green");
        ctx.Expect(ctx.OpenDialog() is null, "confirmationDialog: should close after a choice");

        // present.confirmation.long-choices: a title too long for a dialog's own button is never cut off.
        await ctx.InvokeButtonAsync("Leave Page");
        await Task.Delay(500);
        var leave = ctx.OpenDialog();
        ctx.Expect(leave is { PrimaryButtonText: "", SecondaryButtonText: "", CloseButtonText: "Cancel" },
            $"confirmationDialog: long choices should be a column with Cancel below (own buttons '{leave?.PrimaryButtonText}', '{leave?.SecondaryButtonText}')");
        await ctx.CaptureAsync("confirmation-long");
        await ctx.InvokePopupButtonAsync("Leave and Remove Everything Here");
        await Task.Delay(500);
        ctx.ExpectText("Status: removed");
        ctx.Expect(ctx.OpenDialog() is null, "confirmationDialog: should close after a long choice");

        // present.sheet.dismiss: content shows; dismiss() and Escape both close it and run onDismiss.
        await ctx.InvokeButtonAsync("Show Sheet");
        await Task.Delay(500);
        ctx.Expect(ctx.OpenDialog() is not null && ctx.PopupHasText("Sheet body"), "sheet: should open showing 'Sheet body'");
        await ctx.CaptureAsync("sheet");

        // present.nested: an alert from a sheet shows above it, and answers without closing it.
        ContentDialog? Alert() => ctx.AllIncludingPopups().OfType<ContentDialog>().FirstOrDefault(d => d.Title as string == "Really?");
        foreach (var answer in new[] { "Yes", "No" })
        {
            await ctx.InvokePopupButtonAsync("Ask");
            await Task.Delay(500);
            if (Alert() is { } nested)
            {
                var area = ctx.BoundsOf(nested);
                ctx.Expect(area.Width >= ctx.Root.XamlRoot.Size.Width - 1, $"present.nested: the alert should cover the window (was {area.Width:F0} wide)");
                ctx.Expect(VisualTreeHelper.GetParent(nested) is Panel { Background: SolidColorBrush { Color.A: > 40 } }, "present.nested: the sheet under the alert should be dimmed");
                ctx.Expect(VisualTreeDump.Walk(nested).OfType<Control>().Any(c => c.FocusState != FocusState.Unfocused), "present.nested: the alert should have the focus");
                await ctx.CaptureAsync("nested");
            }
            else ctx.Expect(false, "present.nested: an alert should open above the sheet");
            ctx.Expect(ctx.PopupHasText("Sheet body"), "present.nested: the sheet should stay open under the alert");
            await ctx.InvokePopupButtonAsync(answer);
            await Task.Delay(500);
            ctx.Expect(Alert() is null, "present.nested: the alert should close after its action");
            ctx.Expect(ctx.PopupHasText($"Answer: {answer.ToLowerInvariant()}"), $"present.nested: '{answer}' should reach the open sheet");
        }
        await ctx.InvokePopupButtonAsync("Done");
        await Task.Delay(500);
        ctx.Expect(ctx.OpenDialog() is null, "sheet: dismiss() should close it");
        ctx.ExpectText("Sheet dismissals: 1");
        await ctx.InvokeButtonAsync("Show Sheet");
        await Task.Delay(500);
        ctx.OpenDialog()?.Hide(); // as Escape does
        await Task.Delay(500);
        ctx.ExpectText("Sheet dismissals: 2");

        // present.sheet.room: at least 500 high where the window has that; in a lower one its end stays above the footer.
        await ctx.InvokeButtonAsync("Show Roomy");
        await Task.Delay(600);
        (double Height, double Clear) Roomy()
        {
            var texts = ctx.AllIncludingPopups().OfType<TextBlock>().ToList();
            var close = ctx.AllIncludingPopups().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == "Close roomy");
            var last = ctx.BoundsOf(texts.First(t => t.Text == "Last line"));
            return (last.Bottom - ctx.BoundsOf(texts.First(t => t.Text == "Roomy")).Top, ctx.BoundsOf(close).Top - 17 - last.Bottom);
        }
        var full = ctx.Window.AppWindow.Size;
        var roomy = Roomy();
        ctx.Expect(Math.Abs(roomy.Height - 484) < 2 && Math.Abs(roomy.Clear) < 2, $"sheet.room: 500 high, title 16 from the top, and the footer right below (was {roomy.Height + 16:F0}, {roomy.Clear:F0} above the footer)");
        ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(full.Width, full.Height * 2 / 3));
        await Task.Delay(600);
        var low = Roomy();
        ctx.Expect(low.Height < roomy.Height - 40 && Math.Abs(low.Clear) < 2, $"sheet.room: in a low window it should be lower, its end above the footer (was {low.Height + 16:F0} high, {low.Clear:F0} above the footer)");
        await ctx.CaptureAsync("sheet-room");
        ctx.Window.AppWindow.Resize(full);
        await Task.Delay(600);
        ctx.Expect(Math.Abs(Roomy().Height - roomy.Height) < 2, $"sheet.room: its height should return with the window's (was {Roomy().Height + 16:F0})");
        await ctx.InvokePopupButtonAsync("Close roomy");
        await Task.Delay(500);

        // present.sheet.form: the ideal size asked for, buttons in a trailing footer (Cancel last),
        // and the text field stays in place while its text changes.
        await ctx.InvokeButtonAsync("Show Form");
        await Task.Delay(600);
        var field = ctx.AllIncludingPopups().OfType<TextBox>().FirstOrDefault();
        Button? PopupButton(string label) => ctx.AllIncludingPopups().OfType<Button>().FirstOrDefault(b => VisualTreeDump.TextOf(b) == label);
        if (field is not null && PopupButton("Save") is { } save && PopupButton("Cancel") is { } cancelButton)
        {
            var fieldBounds = ctx.BoundsOf(field);
            ctx.Expect(Math.Abs(fieldBounds.Width - (440 - 48)) < 3, $"sheet.form: a 440-wide sheet has a 392-wide field (was {fieldBounds.Width:F0})");
            var (s, c) = (ctx.BoundsOf(save), ctx.BoundsOf(cancelButton));
            ctx.Expect(c.Left >= s.Right && Math.Abs(c.Right - (fieldBounds.Right + 24 - 16)) < 3, $"sheet.form: Save then Cancel, 16 from the trailing edge like the title (field, padded 24, ends {fieldBounds.Right:F0}; Save {s.Left:F0}-{s.Right:F0}, Cancel {c.Left:F0}-{c.Right:F0})");
            ctx.Expect(Math.Abs(s.Top - (fieldBounds.Top - 24 + 240 + 17)) < 4, $"sheet.form: the footer is under 240 points of content (Save top {s.Top:F0}, field top {fieldBounds.Top:F0})");
            var unloaded = 0;
            field.Unloaded += (_, _) => unloaded++;
            field.Text = "abc";
            await Task.Delay(400);
            ctx.Expect(ctx.PopupHasText("Characters: 3"), "sheet.form: typing should update the sheet");
            ctx.Expect(unloaded == 0, "sheet.form: the field should stay in place while its text changes");
            await ctx.CaptureAsync("sheet-form");
            await ctx.InvokePopupButtonAsync("Save");
            await Task.Delay(500);
            ctx.ExpectText("Status: saved abc");
            ctx.Expect(ctx.OpenDialog() is null, "sheet.form: Save should close it");
        }
        else ctx.Expect(false, "sheet.form: the field and both buttons should show");

        // present.sheet.fit: a sheet that asks for no size is as tall as its content, up to the window.
        await ctx.InvokeButtonAsync("Show Options");
        await Task.Delay(500);
        var lastLine = ctx.AllIncludingPopups().OfType<TextBlock>().FirstOrDefault(t => t.Text == "Last line");
        if (lastLine is not null && PopupButton("Close Options") is { } close)
        {
            var below = ctx.BoundsOf(close).Top - ctx.BoundsOf(lastLine).Bottom;
            ctx.Expect(below is > 16 and < 60, $"sheet.fit: the buttons should follow the content (they are {below:F0} below it)");
            await ctx.CaptureAsync("sheet-fit");
            await ctx.InvokePopupButtonAsync("More lines");
            await Task.Delay(400);
            var bottom = close.TransformToVisual(null).TransformPoint(new(0, close.ActualHeight)).Y;
            var windowHeight = ctx.Root.XamlRoot.Size.Height;
            ctx.Expect(Math.Abs(bottom - (windowHeight - 32 - 16)) < 4, $"sheet.fit: with more than fits it should stop at the window (buttons end at {bottom:F0} of {windowHeight:F0})");
            await ctx.InvokePopupButtonAsync("Close Options");
            await Task.Delay(500);
        }
        else ctx.Expect(false, "sheet.fit: the content and its button should show");

        // Without a title, a toolbar item that doesn't end the sheet is its first row, clear of the edge.
        double ShowerWidth() => ctx.All().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == "Show Untitled").ActualWidth;
        var shower = ShowerWidth();
        await ctx.InvokeButtonAsync("Show Untitled");
        await Task.Delay(500);
        ctx.Expect(Math.Abs(ShowerWidth() - shower) < 1, $"sheet.fit: the button that shows a sheet should keep its width under it ({shower:F0}, then {ShowerWidth():F0})");
        if (PopupButton("Fewer lines") is { } fewer && VisualTreeDump.Walk(ctx.OpenDialog()!).OfType<FrameworkElement>()
                .FirstOrDefault(e => e.Name == "BackgroundElement") is { } panel)
        {
            var above = ctx.BoundsOf(fewer).Top - ctx.BoundsOf(panel).Top;
            ctx.Expect(above is >= 14 and < 24, $"sheet.fit: an untitled sheet's toolbar should be 16 from its edge (it is {above:F0} below it)");
            await ctx.CaptureAsync("sheet-untitled");
            await ctx.InvokePopupButtonAsync("Close Options");
            await Task.Delay(500);
        }
        else ctx.Expect(false, "sheet.fit: the untitled sheet's toolbar item should show");

        // present.popover.anchor: a flyout next to its button; light dismiss resets the binding.
        await ctx.InvokeButtonAsync("Show Popover");
        await Task.Delay(500);
        ctx.ExpectText("Popover: open");
        ctx.Expect(ctx.PopupHasText("Popover body") && !ctx.HasText("Popover body"), "popover: body should show in a flyout");
        await ctx.CaptureAsync("popover");
        await CheckFieldStaysAsync("present.popover.field", "Note length: 3");
        await ctx.LightDismissAsync();
        ctx.ExpectText("Popover: closed");

        // present.alert.field: typing in an alert updates it around the field.
        await ctx.InvokeButtonAsync("Rename");
        await Task.Delay(500);
        await CheckFieldStaysAsync("present.alert.field", "Length: 3");
        await ctx.CaptureAsync("alert-field");
        await ctx.InvokePopupButtonAsync("Apply");
        await Task.Delay(500);
        ctx.ExpectText("Status: named abc");

        async Task CheckFieldStaysAsync(string id, string expected)
        {
            if (ctx.AllIncludingPopups().OfType<TextBox>().FirstOrDefault() is not { } box)
            {
                ctx.Expect(false, $"{id}: a field should show");
                return;
            }
            var left = 0;
            box.Unloaded += (_, _) => left++;
            box.Text = "abc";
            await Task.Delay(400);
            ctx.Expect(ctx.PopupHasText(expected), $"{id}: typing should show '{expected}'");
            ctx.Expect(left == 0, $"{id}: the field should stay in place while its text changes");
        }
    }

    /// <summary>
    /// TepSpacerDemoView: main-axis layout cases (docs/Conformance.md, layout.*), checked by
    /// measuring where elements actually land in the window.
    /// </summary>
    private static Task CheckSpacerAsync(HarnessContext ctx)
    {
        const double tolerance = 2;
        var root = ctx.Root;
        // .padding(16) is the root's Margin; ActualWidth and these bounds are already inside it.
        var contentRight = root.ActualWidth;

        // layout.spacer.push-trailing: Spacer pushes the trailing text to the row's end.
        if (ctx.BoundsOfText("Leading") is { } leading && ctx.BoundsOfText("Trailing") is { } trailing)
        {
            ctx.Expect(leading.Left < tolerance, $"push-trailing: 'Leading' should start at the row start (x={leading.Left:F0})");
            ctx.Expect(Math.Abs(trailing.Right - contentRight) <= tolerance,
                $"push-trailing: 'Trailing' should end at the row end {contentRight:F0} (right={trailing.Right:F0})");
        }
        else ctx.Expect(false, "push-trailing: texts missing");

        // layout.spacer.center-between: two Spacers center the text.
        if (ctx.BoundsOfText("Centered by spacers") is { } centered)
        {
            var mid = (centered.Left + centered.Right) / 2;
            ctx.Expect(Math.Abs(mid - contentRight / 2) <= tolerance,
                $"center-between: text center {mid:F0} should be the row center {contentRight / 2:F0}");
        }
        else ctx.Expect(false, "center-between: text missing");

        // layout.flexible.textfield-fills-row: the TextField takes the rest of the row.
        if (ctx.Find<TextBox>(_ => true) is { } field && ctx.BoundsOfText("Name") is { } label)
        {
            var b = ctx.BoundsOf(field);
            ctx.Expect(b.Left > label.Right && Math.Abs(b.Right - contentRight) <= tolerance,
                $"textfield-fills-row: field should span from after 'Name' to the row end (x {b.Left:F0}..{b.Right:F0})");
        }
        else ctx.Expect(false, "textfield-fills-row: field missing");

        // layout.flexible.equal-max-width: two maxWidth: .infinity frames split the row equally, each button in the middle.
        var halves = ctx.All().OfType<Button>().Where(x => VisualTreeDump.TextOf(x) is "Half A" or "Half B").ToList();
        if (halves.Count == 2)
        {
            var (a, b) = (ctx.BoundsOf(halves[0]), ctx.BoundsOf(halves[1]));
            var (first, second) = ((a.Left + a.Right) / 2, (b.Left + b.Right) / 2);
            ctx.Expect(Math.Abs(first + second - contentRight) <= 2 * tolerance && Math.Abs(second - first - contentRight / 2) <= 8 && a.Width < contentRight / 3,
                $"equal-max-width: the buttons should stand in the middle of the two halves (at {first:F0}, {second:F0} of {contentRight:F0}, {a.Width:F0} wide)");
        }
        else ctx.Expect(false, "equal-max-width: buttons missing");

        // layout.spacer.min-length: a cramped 160-wide row keeps the Spacer's 40pt minimum gap,
        // keeps 'B' inside the row, and wraps the long label instead of overflowing.
        if (ctx.BoundsOfText("Cramped label that is wide") is { } cramped && ctx.BoundsOfText("B") is { } bText)
        {
            ctx.Expect(bText.Left - cramped.Right >= 40 - tolerance,
                $"min-length: gap before 'B' should be at least 40 (was {bText.Left - cramped.Right:F0})");
            ctx.Expect(bText.Right - cramped.Left <= 160 + tolerance,
                $"min-length: the row should fit its 160 frame (spans {bText.Right - cramped.Left:F0})");
            ctx.Expect(cramped.Height > bText.Height * 1.5,
                $"min-length: the cramped label should wrap (height {cramped.Height:F0} vs one line {bText.Height:F0})");
        }
        else ctx.Expect(false, "min-length: texts missing");

        // layout.spacer.push-footer: in a 160-tall VStack, the Spacer pushes 'Footer' to the bottom.
        if (ctx.BoundsOfText("Top") is { } top && ctx.BoundsOfText("Footer") is { } footer)
        {
            ctx.Expect(Math.Abs(footer.Bottom - top.Top - 160) <= tolerance,
                $"push-footer: 'Footer' should end 160 below 'Top' starts (was {footer.Bottom - top.Top:F0})");
        }
        else ctx.Expect(false, "push-footer: texts missing");

        // layout.frame.center / layout.frame.alignment: a Text in a fixed frame sits at the
        // frame's alignment, and padding before the frame is inside its size.
        FrameworkElement? FrameOf(string text) => VisualTreeHelper.GetParent(ctx.TextBlockWith(text)) as Border;
        if (FrameOf("Framed center") is { } centerBox && ctx.BoundsOfText("Framed center") is { } ct)
        {
            var b = ctx.BoundsOf(centerBox);
            ctx.Expect(Math.Abs(b.Width - 220) <= 1 && Math.Abs(b.Height - 60) <= 1,
                $"frame.center: .padding(8).frame(width: 220, height: 60) should be 220x60 with the padding inside (was {b.Width:F0}x{b.Height:F0})");
            ctx.Expect(Math.Abs((b.Left + b.Right) / 2 - (ct.Left + ct.Right) / 2) <= 1 && Math.Abs((b.Top + b.Bottom) / 2 - (ct.Top + ct.Bottom) / 2) <= 1,
                $"frame.center: the text should be centered in its frame (frame {b}, text {ct})");
        }
        else ctx.Expect(false, "frame.center: the framed text should be laid out in a frame box");
        // layout.frame.minimum: the same in a frame that only has a least size.
        if (FrameOf("7") is { } leastBox && ctx.BoundsOfText("7") is { } seven)
        {
            var b = ctx.BoundsOf(leastBox);
            ctx.Expect(Math.Abs(b.Width - 60) <= 1 && Math.Abs(b.Height - 34) <= 1, $"frame.minimum: .frame(minWidth: 60, minHeight: 34) should be 60x34 (was {b.Width:F0}x{b.Height:F0})");
            ctx.Expect(Math.Abs((b.Left + b.Right) / 2 - (seven.Left + seven.Right) / 2) <= 1 && Math.Abs((b.Top + b.Bottom) / 2 - (seven.Top + seven.Bottom) / 2) <= 1,
                $"frame.minimum: the text should be centered in its frame (frame {b}, text {seven})");
        }
        else ctx.Expect(false, "frame.minimum: the framed text should be laid out in a frame box");
        if (FrameOf("8") is { } cornerBox && ctx.BoundsOfText("8") is { } eight)
        {
            var b = ctx.BoundsOf(cornerBox);
            ctx.Expect(Math.Abs(b.Right - eight.Right) <= 1 && Math.Abs(b.Bottom - eight.Bottom) <= 1, $"frame.minimum: the text should be at its frame's lower right corner (frame {b}, text {eight})");
        }
        else ctx.Expect(false, "frame.minimum: the text in the corner should be laid out in a frame box");
        if (FrameOf("Framed leading") is { } leadBox && ctx.BoundsOfText("Framed leading") is { } lt)
        {
            var b = ctx.BoundsOf(leadBox);
            ctx.Expect(Math.Abs(lt.Left - b.Left) <= 1 && Math.Abs((b.Top + b.Bottom) / 2 - (lt.Top + lt.Bottom) / 2) <= 1 && Math.Abs(b.Width - 220) <= 1,
                $"frame.alignment: alignment: .leading should put the text at the frame's leading edge, vertically centered (frame {b}, text {lt})");
        }
        else ctx.Expect(false, "frame.alignment: the framed text should be laid out in a frame box");

        return Task.CompletedTask;
    }

    /// <summary>TepLayoutDemoView: stack alignment, ZStack, onTapGesture, Menu.</summary>
    private static async Task CheckLayoutAsync(HarnessContext ctx)
    {
        // layout.frame.stack-position: a stack in a frame larger than its content sits at the frame's alignment.
        // layout.frame.capped-fill: a field with a maximum width sits at its stack's alignment (leading).
        if (ctx.BoundsOfText("Held in the middle") is { } held && ctx.BoundsOfText("Held at the end") is { } heldEnd &&
            ctx.Find<TextBox>(t => t.PlaceholderText == "Capped field") is { } cappedField)
        {
            var field = ctx.BoundsOf(cappedField);
            // The end row starts below the 36-high frame and a 1-high line.
            var below = heldEnd.Top - 1 - held.Bottom;
            ctx.Expect(Math.Abs(below - (36 - held.Height) / 2) <= 3, $"stack-position: a 36-high frame should center its text, but {below:F0} is left below it");
            ctx.Expect(heldEnd.Left > field.Right, $"stack-position: a trailing frame should hold its row at the end (x={heldEnd.Left:F0})");
            ctx.Expect(field.Left <= 2 && Math.Abs(field.Width - 200) <= 2, $"capped-fill: expected 200 wide at the leading edge, got {field}");
            var boxed = ctx.Find<TextBox>(t => t.PlaceholderText == "Boxed field") is { } boxedField ? ctx.BoundsOf(boxedField) : default;
            ctx.Expect(Math.Abs(boxed.Right - heldEnd.Right) <= 2 && Math.Abs(boxed.Width - 200) <= 2,
                $"capped-fill: a trailing box should hold its field at {heldEnd.Right:F0}, got {boxed}");
        }
        else ctx.Expect(false, "stack-position: demo views missing");

        HorizontalAlignment? H(string text) => ctx.StackChildOf(ctx.TextBlockWith(text))?.HorizontalAlignment;
        VerticalAlignment? V(string text) => ctx.StackChildOf(ctx.TextBlockWith(text))?.VerticalAlignment;

        ctx.Expect(H("Centered title") == HorizontalAlignment.Center, "default VStack child should be centered");
        ctx.Expect(H("Leading short") == HorizontalAlignment.Left, "VStack(alignment: .leading) child should be left-aligned");
        ctx.Expect(V("Top") == VerticalAlignment.Top, "HStack(alignment: .top) child should be top-aligned");
        ctx.Expect(H("Front") == HorizontalAlignment.Right && V("Front") == VerticalAlignment.Bottom,
            "ZStack(alignment: .bottomTrailing) child should sit bottom-right");
        ctx.Expect(ctx.TextBlockWith("Back layer text") is not null && ctx.TextBlockWith("Front") is not null,
            "both ZStack layers should be in the tree");

        // onTapGesture through UI Automation (as Narrator would activate it).
        var tapHost = ctx.Find<TepWinUI.Host.TepTapGestureHost>(_ => true);
        ctx.Expect(tapHost is not null, "onTapGesture should render a TepTapGestureHost");
        var writes = ctx.Renderer!.AlignmentWrites;
        if (tapHost is not null) await ctx.InvokeAsync(tapHost, "onTapGesture host");
        ctx.ExpectText("Taps: 1");
        // layout.kept-alignment: another text in one view leaves the alignment of all others as it is.
        writes = ctx.Renderer.AlignmentWrites - writes;
        ctx.Expect(writes is > 0 and <= 10, $"layout.kept-alignment: only the changed views should be aligned anew, not all ({writes} written)");

        // Menu: opens as a drop-down, items run their actions, the menu closes afterwards.
        ctx.Expect(ctx.Find<DropDownButton>(_ => true) is not null, "Menu should render as a DropDownButton");
        // menu.kept: only a menu whose items change is filled again, whatever .NET has cleaned up since.
        GC.Collect();
        GC.WaitForPendingFinalizers();
        GC.Collect();
        var fills = ctx.Renderer.MenuFills;
        if (await ctx.ExpandAsync("Actions"))
        {
            await ctx.InvokePopupButtonAsync("Add 10");
            ctx.ExpectText("Taps: 11");
            ctx.Expect(fills > 0 && ctx.Renderer.MenuFills == fills, $"menu.kept: another number of taps should fill no menu again ({ctx.Renderer.MenuFills - fills} filled, {fills} before)");
            ctx.Expect(!VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).Any(p => p.IsOpen && p.Child is FlyoutPresenter or MenuFlyoutPresenter),
                "menu flyout should close after choosing an item");
        }

        // menu.native: a Menu is the platform's own menu, not a box of buttons.
        var actions = ctx.Find<DropDownButton>(b => VisualTreeDump.TextOf(b) == "Actions")!;
        if (actions.Flyout is MenuFlyout menu)
        {
            string Describe(MenuFlyoutItemBase i) => i switch
            {
                RadioMenuFlyoutItem r => $"({(r.IsChecked ? "x" : " ")}) {r.Text}",
                ToggleMenuFlyoutItem t => $"[{(t.IsChecked ? "x" : " ")}] {t.Text}",
                MenuFlyoutSubItem s => $"{(s.Icon is null ? "" : "*")}{s.Text} > {string.Join(", ", s.Items.Select(Describe))}",
                MenuFlyoutItem m => $"{(m.Icon is null ? "" : "*")}{m.Text}{(m.IsEnabled ? "" : " (off)")}",
                _ => "-",
            };
            var items = string.Join(" | ", menu.Items.Select(Describe));
            const string wanted = "Add 10 | Reset | - | Options (off) | *Starred | [ ] Flag | Size > ( ) Small, (x) Large | *More > Inner | - | Erase | Ask first";
            ctx.Expect(items == wanted, $"menu.native: expected '{wanted}', got '{items}'");

            // menu.items: choosing an item acts, and the menu follows the state.
            if (await ctx.ExpandAsync("Actions")) await ctx.InvokePopupButtonAsync("Starred");
            ctx.ExpectText("Taps: 12");
            var flag = menu.Items.OfType<ToggleMenuFlyoutItem>().First();
            if (await ctx.ExpandAsync("Actions") && Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(flag)?
                    .GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.Toggle) is Microsoft.UI.Xaml.Automation.Provider.IToggleProvider toggler) toggler.Toggle();
            await Task.Delay(300);
            ctx.Expect(menu.Items.OfType<ToggleMenuFlyoutItem>().FirstOrDefault()?.IsChecked == true, "menu.items: the toggle's item should be checked");
            menu.Hide();

            // menu.alert: an alert on a menu item shows after the menu has closed.
            if (await ctx.ExpandAsync("Actions")) await ctx.InvokePopupButtonAsync("Ask first");
            await Task.Delay(400);
            await ctx.InvokePopupButtonAsync("Yes");
            ctx.ExpectText("Taps: 17");
        }
        else ctx.Expect(false, $"menu.native: a Menu should open a MenuFlyout (was {actions.Flyout?.GetType().Name})");
        // It is made when it opens, see menu.context.filled.
        FrameworkElementAutomationPeer.CreatePeerForElement(actions).ShowContextMenu();
        await Task.Delay(400);
        var contextMenu = VisualTreeDump.Walk(ctx.Root).OfType<FrameworkElement>().Select(e => e.ContextFlyout).FirstOrDefault(f => f is not null and not TextCommandBarFlyout);
        ctx.Expect(contextMenu is MenuFlyout { Items: [MenuFlyoutItem { Text: "From context" }] }, $"menu.context: a .contextMenu should be a MenuFlyout (was {contextMenu?.GetType().Name})");
        contextMenu?.Hide();
    }

    /// <summary>TepControlsDemoView: Slider, Stepper, ProgressView styles, Gauge, DatePicker, ColorPicker, TextEditor, Link, GroupBox, DisclosureGroup, disabled, help.</summary>
    private static async Task CheckControlsAsync(HarnessContext ctx)
    {
        ctx.ExpectText("Controls Conformance");
        ctx.Expect(ctx.Find<Slider>(_ => true) is not null, "controls.slider: expected native Slider");
        ctx.Expect(ctx.Find<ProgressBar>(_ => true) is not null, "controls.progress-linear: expected ProgressBar");
        ctx.Expect(ctx.Find<ProgressRing>(_ => true) is not null, "controls.progress-circular: expected ProgressRing");
        // controls.progress-label: above a bar, below a spinner.
        FrameworkElement? Label(string text) => ctx.Find<TextBlock>(t => t.Text == text);
        FrameworkElement? Beside(FrameworkElement? label, bool isBar) => label is null ? null
            : VisualTreeDump.Walk(VisualTreeHelper.GetParent(label)).OfType<FrameworkElement>().FirstOrDefault(e => isBar ? e is ProgressBar : e is ProgressRing);
        double Top(FrameworkElement? element) => element?.TransformToVisual(ctx.Root).TransformPoint(default).Y ?? double.NaN;
        var (copying, waiting) = (Label("Copying files"), Label("Waiting for others"));
        ctx.Expect(copying is { ActualWidth: > 40 } && Top(copying) < Top(Beside(copying, true)) && Beside(copying, true) is { ActualWidth: > 150 }, "controls.progress-label: a bar's label should be above it");
        ctx.Expect(waiting is { ActualWidth: > 40 } && Top(waiting) > Top(Beside(waiting, false)), "controls.progress-label: a spinner's title should be below it");
        ctx.Expect(Beside(Label("On its way"), true) is { ActualWidth: > 200 }, "controls.progress-label: a bar without a value should fill the width");
        foreach (var (bar, name) in new[] { (Beside(copying, true), "Copying files"), (Beside(waiting, false), "Waiting for others") })
        {
            var told = bar is null ? null : FrameworkElementAutomationPeer.CreatePeerForElement(bar)?.GetName();
            ctx.Expect(told?.EndsWith(name, StringComparison.Ordinal) == true, $"controls.progress-label: a screen reader should be told '{name}', not '{told}'"); // WinUI puts "Busy" before it
        }
        // menu.symbol: as a button has it.
        var sort = ctx.Find<DropDownButton>(b => VisualTreeDump.TextOf(b)?.Contains("Sort", StringComparison.Ordinal) == true);
        ctx.Expect(sort is not null && VisualTreeDump.Walk(sort).OfType<FontIcon>().Any() && Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(sort) == "Sort", "menu.symbol: a menu's button should have its symbol and be named by its title");
        var gauge = Label("Load") is { } load ? VisualTreeDump.Walk(VisualTreeHelper.GetParent(load)).OfType<ProgressBar>().FirstOrDefault() : null;
        ctx.Expect(gauge is { ActualWidth: > 200 }, $"controls.gauge: a gauge should fill the width (was {gauge?.ActualWidth:F0})");
        // controls.progress-frame: spinners in a tall frame and in one with a minimum height stay round, in its middle.
        foreach (var name in new[] { "Tall spinner", "Roomy spinner" })
        {
            var ring = ctx.Find<ProgressRing>(r => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(r) == name);
            var frame = ring is null ? null : VisualTreeHelper.GetParent(ring) as FrameworkElement;
            ctx.Expect(ring is { ActualWidth: > 0 } && Math.Abs(ring.ActualWidth - ring.ActualHeight) < 1 && frame is not null && Math.Abs(frame.ActualHeight - 90) < 1,
                $"controls.progress-frame: '{name}' should be round in a frame 90 high (was {ring?.ActualWidth:F0}x{ring?.ActualHeight:F0} in {frame?.ActualHeight:F0})");
        }
        var linkButton = ctx.Find<HyperlinkButton>(_ => true);
        ctx.Expect(linkButton is not null, "controls.link: expected HyperlinkButton");
        if (linkButton is not null && VisualTreeDump.Walk(linkButton).OfType<TextBlock>().FirstOrDefault() is { } linkText)
            ctx.Expect(Math.Abs(ctx.BoundsOf(linkText).Left - ctx.BoundsOf(linkButton).Left) < 1, "controls.link: its text should start at its edge");
        ctx.Expect(ctx.Find<Expander>(_ => true) is not null, "controls.disclosure: expected Expander");
        // controls.labels-hidden: no label is drawn, and assistive technologies still get it.
        var unlabeled = ctx.Find<ComboBox>(c => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(c) == "Hidden label");
        ctx.Expect(unlabeled is { Header: null }, "controls.labels-hidden: expected a ComboBox named, not headed, 'Hidden label'");
        ctx.ExpectText("Grouped metrics");
        // controls.groupbox: a card hugs its content, or fills the width when its content does.
        double CardWidth(string text)
        {
            DependencyObject? d = ctx.TextBlockWith(text);
            while (d is not null and not Border { CornerRadius.TopLeft: 8 }) d = VisualTreeHelper.GetParent(d);
            return (d as Border)?.ActualWidth ?? 0;
        }
        ctx.Expect(CardWidth("Full width") > 2 * CardWidth("Grouped metrics") && CardWidth("Grouped metrics") > 0,
            $"controls.groupbox: expected a filling card, got {CardWidth("Full width"):0} beside a hugging {CardWidth("Grouped metrics"):0}");

        var disabledBtn = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Disabled Action");
        ctx.Expect(disabledBtn is { IsEnabled: false }, "controls.disabled: Disabled Action button should have IsEnabled == false");

        ctx.Expect(ctx.TextBlockWith("Secret detail") is null, "controls.disclosure: should start collapsed");
        await ctx.InvokeButtonAsync("Toggle Advanced");
        ctx.ExpectText("Secret detail");

        // controls.disclosure-label: a label view is the header; without a binding the group opens itself.
        var custom = ctx.Find<Expander>(e => e.Header is TextBlock { Text: "Custom heading" });
        ctx.Expect(custom is not null, "controls.disclosure-label: the label view should be the expander's header");
        if (custom is not null)
        {
            var (heading, box) = (ctx.BoundsOf((TextBlock)custom.Header), ctx.BoundsOf(custom));
            ctx.Expect(heading.Width > 0 && heading.Left - box.Left < 30, $"controls.disclosure-label: the label should lead the header (at {heading.Left - box.Left:F0})");
            ctx.Expect(!custom.IsExpanded && ctx.TextBlockWith("Unbound detail") is null, "controls.disclosure-label: without a binding it should start collapsed");
            custom.IsExpanded = true;
            await Task.Delay(500);
            ctx.ExpectText("Unbound detail");
            ctx.ExpectText("Custom heading");
            custom.IsExpanded = false;
            await Task.Delay(500);
            ctx.Expect(ctx.TextBlockWith("Unbound detail") is null, "controls.disclosure-label: closing it should remove the content");
        }

        // controls.disclosure-name: a screen reader hears the label, on the group and on the button in its header that has the focus.
        void Called(string name)
        {
            var group = ctx.Find<Expander>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == name);
            var button = group is null ? null : VisualTreeDump.Walk(group).OfType<Microsoft.UI.Xaml.Controls.Primitives.ToggleButton>().FirstOrDefault();
            var heard = button is null ? "no button" : Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(button).GetName();
            ctx.Expect(group is not null && heard == name, $"controls.disclosure-name: the group and its button should be called '{name}' ({(group is null ? "no such group" : heard)})");
        }
        Called("Advanced");
        Called("Custom heading");
        Called("Storage, 0 files");
        Called("Own name");
        await ctx.InvokeButtonAsync("Add a file");
        await Task.Delay(200);
        Called("Storage, 1 files");

        // controls.stepper-label: a label made of views stands above the field, follows the value and names the field.
        NumberBox Copies() => ctx.Find<NumberBox>(b => b.Maximum == 9)!;
        async Task Labelled(string words)
        {
            await ctx.ExpectSoonAsync(words, "controls.stepper-label");
            var box = Copies();
            var label = VisualTreeDump.Walk(box).OfType<TextBlock>().FirstOrDefault(t => t.Text == words);
            var field = VisualTreeDump.Walk(box).OfType<TextBox>().FirstOrDefault();
            var isAbove = label is not null && field is not null && label.ActualHeight > 0 &&
                label.TransformToVisual(field).TransformPoint(new Windows.Foundation.Point(0, label.ActualHeight)).Y <= 1;
            ctx.Expect(isAbove, $"controls.stepper-label: '{words}' should stand above the stepper's field");
            var heard = field is null ? "no field" : Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(field).GetName();
            ctx.Expect(heard.StartsWith(words), $"controls.stepper-label: the field should be called '{words}' (WinUI adds the limits), not '{heard}'");
        }
        await Labelled("Copies: 1");
        Copies().Value = 2;
        await Labelled("Copies: 2");

        // Hidden, it still names the field, and it comes back with the value it has by then.
        string Heard(NumberBox box) => Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer
            .CreatePeerForElement(VisualTreeDump.Walk(box).OfType<TextBox>().First()).GetName();
        string Shown(NumberBox box) => string.Join(" / ", VisualTreeDump.Walk(box).OfType<TextBlock>()
            .Where(t => t.ActualHeight > 0 && (t.Text.StartsWith("Copies") || t.Text.StartsWith("Pages") || t.Text.StartsWith("On "))).Select(t => t.Text));
        void Is(NumberBox box, string shown, string heard) => ctx.Expect(Shown(box) == shown && Heard(box).StartsWith(heard) && (heard.Length > 0 || !Heard(box).Contains("Pages")),
            $"controls.stepper-label: should show '{shown}' and be called '{heard}', not '{Shown(box)}' and '{Heard(box)}'");
        await ctx.InvokeButtonAsync("Hide copies");
        await Task.Delay(300);
        Is(Copies(), "", "Copies: 2");
        Copies().Value = 3;
        await Task.Delay(300);
        Is(Copies(), "", "Copies: 3");
        await ctx.InvokeButtonAsync("Hide copies");
        await Task.Delay(300);
        Is(Copies(), "Copies: 3", "Copies: 3");
        Copies().Value = 4;
        await Task.Delay(300);
        Is(Copies(), "Copies: 4", "Copies: 4");

        // controls.stepper-format: one field that shows the value as the format writes it, and two buttons for steps.
        TextBox? Share() => ctx.Find<TextBox>(b => b.Text.EndsWith('%'));
        async Task ShareIs(string text, string after)
        {
            for (var wait = 0; wait < 20 && Share()?.Text != text; wait++) await Task.Delay(50);
            ctx.Expect(Share()?.Text == text, $"controls.stepper-format: the field should show {text} {after}, not '{Share()?.Text}'");
        }
        await ShareIs("50%", "at first");
        Share()?.StartBringIntoView(new() { AnimationDesired = false, VerticalAlignmentRatio = 0.5 });
        await Task.Delay(300);
        await ctx.CaptureAsync("stepper");
        Button Step(string name) => ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == name)!;
        ctx.Expect(Share() is { } one && VisualTreeDump.Walk(ctx.Root).OfType<NumberBox>().All(box => !VisualTreeDump.Walk(box).Contains(one)),
            "controls.stepper-format: the field should not be that of a NumberBox, which knows no formats");
        foreach (var (name, text) in new[] { ("Increment", "75%"), ("Increment", "100%"), ("Decrement", "75%"), ("Increment", "100%") })
        {
            await ctx.InvokeAsync(Step(name), name);
            await ShareIs(text, $"after {name}");
        }
        ctx.Expect(!Step("Increment").IsEnabled && Step("Decrement").IsEnabled, "controls.stepper-format: at the end of its range only the way back should be open");

        // Several views are all shown, and a label can go and come back.
        NumberBox Pages() => ctx.Find<NumberBox>(b => b.Maximum == 8)!;
        Is(Pages(), "Pages: 4 / On both sides", "Pages: 4, On both sides");
        await ctx.InvokeButtonAsync("Drop pages");
        await Task.Delay(300);
        Is(Pages(), "", "");
        await ctx.InvokeButtonAsync("Drop pages");
        await Task.Delay(300);
        Is(Pages(), "Pages: 4 / On both sides", "Pages: 4, On both sides");
    }

    private static FrameworkElement? Identified(HarnessContext ctx, string id) =>
        ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id);

    /// <summary>Where a view is drawn in the window, with its transforms. Empty if it isn't there.</summary>
    private static Windows.Foundation.Rect DrawnAt(HarnessContext ctx, string id) =>
        Identified(ctx, id) is { } view ? view.TransformToVisual(null).TransformBounds(new(0, 0, view.ActualWidth, view.ActualHeight)) : Windows.Foundation.Rect.Empty;

    /// <summary>drawing.measured: the colors on the screen of what effects make of a view.</summary>
    private static async Task CheckViewEffectsAsync(HarnessContext ctx)
    {
        await Task.Delay(800);
        using var taken = ctx.TakeMouse();
        if (taken is not { } mouse)
        {
            ctx.Expect(false, "the window has to be in front for the mouse");
            return;
        }
        async Task<Windows.UI.Color> At(string place, double x, double y)
        {
            var bounds = Identified(ctx, place) is { } view ? ctx.BoundsOf(view) : default;
            return await mouse.ColorAtAsync(new Windows.Foundation.Point(bounds.X + x, bounds.Y + y));
        }
        async Task Is(string what, string place, double x, double y, int red, int green, int blue, int by = 6)
        {
            var c = await At(place, x, y);
            ctx.Expect(Math.Abs(c.R - red) <= by && Math.Abs(c.G - green) <= by && Math.Abs(c.B - blue) <= by,
                $"drawing.measured: {what}: {place} at {x}, {y} should be {red} {green} {blue}, not {c.R} {c.G} {c.B}");
        }

        await Is("colorInvert should turn red into cyan", "invert", 40, 20, 0, 255, 255);
        await Is("grayscale should leave blue its lightness", "gray", 40, 20, 18, 18, 18, 12);
        var hue = await At("hue", 40, 20);
        ctx.Expect(hue.G > hue.R + 60 && hue.G > hue.B + 60, $"drawing.measured: hueRotation by a third should turn red into green, not {hue.R} {hue.G} {hue.B}");
        await Is("brightness should add to each part", "brighter", 40, 20, 153, 153, 153);
        await Is("contrast should move the parts away from the middle", "contrast", 40, 20, 204, 204, 204);
        await Is("colorMultiply should leave what both have", "multiplied", 40, 20, 0, 255, 0);
        await Is("luminanceToAlpha should make black clear", "luminance", 10, 20, 255, 255, 255);
        await Is("luminanceToAlpha should leave white opaque", "luminance", 70, 20, 255, 255, 255);

        async Task<bool> IsSoft(double at) => (await At("blur", 40 - at, 20)) is { R: > 12 and < 200 };
        await Is("blur should mix both sides at the line between them", "blur", 40, 20, 128, 128, 128, 25);
        ctx.Expect(await IsSoft(6), "drawing.measured: a blur of 6 should reach 6 points from the line");
        await Is("a background outside of a blur should stay sharp", "background", 12, 7, 255, 0, 0);
        await Is("a background outside of a blur should end at its edge", "background", 7, 20, 255, 255, 255);

        await Is("a mask should show the view where it is opaque", "circle mask", 40, 20, 255, 0, 0);
        await Is("a mask should hide the view where it is clear", "circle mask", 10, 20, 255, 255, 255);
        await Is("a mask should show as much as it is opaque", "half clear", 10, 20, 255, 127, 127);
        await Is("a mask should be where its alignment puts it", "half clear", 30, 20, 255, 255, 255);
        await Is("a view under a mask should keep its own place and opacity", "moved", 45, 20, 255, 127, 127);
        await Is("a view under a mask should be nowhere else", "moved", 35, 20, 255, 255, 255);
        await Is("a mask should stay where the view was before it moved", "moved", 55, 20, 255, 255, 255);

        await Is("clipShape should show what is inside an outline", "outline", 20, 30, 255, 0, 0);
        await Is("clipShape should hide what is outside an outline", "outline", 60, 10, 255, 255, 255);
        await Is("clipShape(Circle()) should show the middle", "circle", 40, 20, 255, 0, 0);
        await Is("clipShape(Circle()) should be as wide as the shorter side", "circle", 15, 20, 255, 255, 255);
        await Is("a background outside of an outline should be whole", "around", 55, 14, 0, 0, 255);
        await Is("the view in it should be clipped", "around", 26, 26, 255, 0, 0);

        await Is("multiply should mix with the view below", "multiply", 40, 20, 0, 255, 0);
        await Is("multiply should leave the rest of the view below", "multiply", 10, 20, 255, 255, 0);
        await Is("difference should mix with the view below", "difference", 40, 20, 0, 255, 0);
        await Is("an effect should be made of the clipped view", "both", 20, 30, 0, 255, 255);
        await Is("an effect of a clipped view should leave the outside alone", "both", 60, 10, 255, 255, 255);

        await Is("a mesh should have the first color at its side", "mesh", 2, 20, 255, 0, 0, 12);
        await Is("a mesh should mix its colors between them", "mesh", 40, 20, 128, 0, 128, 12);
        await Is("a mesh should have the last color at its other side", "mesh", 78, 20, 0, 0, 255, 12);
        var soft = new List<int>();
        for (var i = 0; i < 16; i++) soft.Add((await At("mesh", 38 + (i + 0.5) / ctx.Root.XamlRoot.RasterizationScale, 20)).R);
        ctx.Expect(soft.Zip(soft.Skip(1)).All(p => p.First - p.Second is >= 0 and <= 8) && soft.Distinct().Count() > 10,
            $"drawing.measured: a mesh should have no steps between its colors, not {string.Join(" ", soft)}");

        var lines = Identified(ctx, "raised") is { } raised ? VisualTreeDump.Walk(raised).OfType<TextBlock>().Where(t => t.Text == "lowhigh").ToList() : [];
        ctx.Expect(lines.Count == 2 && Math.Abs(ctx.BoundsOf(lines[0]).Top - ctx.BoundsOf(lines[1]).Top - 8) < 1 && Math.Abs(ctx.BoundsOf(lines[0]).Left - ctx.BoundsOf(lines[1]).Left) < 1,
            $"drawing.measured: a part of a text in a canvas should be 8 higher, not {string.Join(" | ", lines.Select(ctx.BoundsOf))}");

        // A line one point wide on both sides of the middle, pixel by pixel.
        var scale = ctx.Root.XamlRoot.RasterizationScale;
        var steps = Enumerable.Range(-3, 8).Select(i => 40 + (i + 0.5) / scale).ToList();
        var (plain, drawn) = (new List<int>(), new List<int>());
        foreach (var x in steps)
        {
            plain.Add((await At("plain line", x, 20)).R);
            drawn.Add((await At("drawn line", x, 20)).R);
        }
        ctx.Expect(plain.Min() < 60 && plain.Zip(drawn).All(p => Math.Abs(p.First - p.Second) <= 8),
            $"drawing.measured: a view should be as sharp through an effect as without one, {string.Join(" ", plain)} and not {string.Join(" ", drawn)}");

        foreach (var glass in new[] { "material", "glass" })
        {
            var (dark, light) = ((await At(glass, 42, 20)).G, (await At(glass, 46, 20)).G);
            var (outsideDark, outsideLight) = ((await At(glass, 2, 20)).G, (await At(glass, 6, 20)).G);
            ctx.Expect(outsideLight - outsideDark > 200 && Math.Abs(light - dark) < 12,
                $"drawing.measured: stripes behind a {glass} should run together, {outsideDark} and {outsideLight} beside it, but {dark} and {light} behind it");
        }
        await Is("glass should have the corners of its shape", "glass", 18, 2, 0, 0, 0, 20);

        if (Identified(ctx, "scrolled") is { } scrolled && VisualTreeDump.Walk(scrolled).OfType<ScrollViewer>().FirstOrDefault() is { } viewer)
        {
            await Is("a view should start above what is scrolled to later", "scrolled", 40, 20, 255, 255, 255);
            viewer.ChangeView(null, viewer.ScrollableHeight, null, true);
            await Task.Delay(400);
            await Is("a masked view that is scrolled to should be drawn", "scrolled", 40, 20, 255, 0, 0);
        }
        else ctx.Expect(false, "drawing.measured: there should be a view that scrolls");

        if (ctx.TextBlockWith("Clicked 0") is { } label)
        {
            var bounds = ctx.BoundsOf(label);
            await mouse.MoveAsync(new Windows.Foundation.Point(bounds.X + bounds.Width / 2, bounds.Y + bounds.Height / 2));
            await mouse.LeftAsync(true);
            await mouse.LeftAsync(false);
            await Task.Delay(200);
        }
        ctx.ExpectText("Clicked 1");

        await ctx.InvokeButtonAsync("Change");
        await Task.Delay(400);
        ctx.Expect(!await IsSoft(6), "drawing.measured: a blur should follow its radius");
        await Is("a mask should follow its view", "half clear", 50, 20, 255, 127, 127);
        foreach (var y in new[] { 4.0, 20, 36 })
        {
            await Is("a mask should have a sharp edge from top to bottom", "half clear", 60 - 0.5 / scale, y, 255, 127, 127);
            await Is("a mask should have a sharp edge from top to bottom", "half clear", 60 + 0.5 / scale, y, 255, 255, 255);
        }
    }

    /// <summary>TepArrangementsDemoView: each feature is measured by the places of its views.</summary>
    private static async Task CheckArrangementsAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        await ctx.CaptureAsync("start");
        Windows.Foundation.Rect At(string id) => DrawnAt(ctx, id);
        bool Near(double a, double b, double by = 1) => Math.Abs(a - b) <= by;
        string Text(Windows.Foundation.Rect r) => r.IsEmpty ? "nothing" : $"{r.Left:F0},{r.Top:F0} {r.Width:F0}x{r.Height:F0}";

        var cells = Enumerable.Range(0, 5).Select(i => At($"cell {i}")).ToList();
        ctx.Expect(cells.All(c => !c.IsEmpty) && Near(cells[0].Left, cells[1].Left) && Near(cells[1].Top, cells[0].Top + 24) && Near(cells[0].Height, 20) && Near(cells[1].Height, 30)
            && Near(cells[2].Left, cells[0].Left + 46) && Near(cells[2].Top, cells[0].Top) && Near(cells[4].Left, cells[0].Left + 92),
            $"layout.measured: a LazyHGrid should fill its rows first, column by column, not {string.Join(" | ", cells.Select(Text))}");

        var (first, second) = (At("chip 0"), At("chip 1"));
        ctx.Expect(Near(second.Left - first.Left, 58) && Near(second.Top, first.Top) && Near(first.Width, 50),
            $"layout.measured: a LazyHStack should lay its views in a row, 8 apart, not {Text(first)} | {Text(second)}");

        ctx.Expect(ctx.HasText("Trunk") && ctx.HasText("Stone") && !ctx.HasText("Twig"), "layout.measured: an outline should start closed");
        var trunk = ctx.TextBlockWith("Trunk");
        if (trunk is not null && FindAncestor<Expander>(trunk, _ => true) is { } branch) branch.IsExpanded = true;
        else ctx.Expect(false, "layout.measured: a branch of an outline should be able to open");
        await Task.Delay(600);
        ctx.Expect(ctx.BoundsOfText("Twig") is { } twig && ctx.BoundsOfText("Leaf") is { } leaf && ctx.BoundsOfText("Trunk") is { } above && ctx.BoundsOfText("Stone") is { } stone
            && above.Bottom <= twig.Top + 1 && twig.Bottom <= leaf.Top + 1 && leaf.Bottom <= stone.Top + 1 && twig.Left > above.Left + 5,
            $"layout.measured: an open branch should show its views below it, further in ({ctx.BoundsOfText("Trunk")}, {ctx.BoundsOfText("Twig")}, {ctx.BoundsOfText("Stone")})");

        var (split, left, upper, lower) = (At("split"), At("left part"), At("upper part"), At("lower part"));
        ctx.Expect(left.Width >= 60 && upper.Left >= left.Right && Near(lower.Right, split.Right, 1.5) && Near(left.Height, split.Height, 1.5) && lower.Top >= upper.Bottom
            && Near(lower.Left, upper.Left) && Near(lower.Bottom, split.Bottom, 1.5),
            $"layout.measured: splits should share their room side by side and one above the other, not {Text(left)} | {Text(upper)} | {Text(lower)} in {Text(split)}");

        ctx.ExpectText("Waiting");
        await ctx.InvokeButtonAsync("Load");
        for (var i = 0; i < 40 && Identified(ctx, "loaded") is null; i++) await Task.Delay(50);
        await Task.Delay(200);
        var loaded = At("loaded");
        ctx.Expect(Near(loaded.Width, 8) && Near(loaded.Height, 4) && !ctx.HasText("Waiting"), $"layout.measured: an AsyncImage should show its picture of 8 by 4, not {Text(loaded)}");

        // The border lies inside the view's edge: red at 2, what is behind the view at 7.
        // The text has the name. Around it are the box with the padding, and what holds that and the line.
        if (Identified(ctx, "bordered") is { } named && ctx.StackChildOf(named) is { } box && VisualTreeHelper.GetParent(box) is FrameworkElement bordered)
        {
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(bordered);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            bool IsRed(double x, double y)
            {
                var scale = bitmap.PixelWidth / bordered.ActualWidth;
                var i = ((int)(y * scale) * bitmap.PixelWidth + (int)(x * scale)) * 4;
                return i + 3 < pixels.Length && pixels[i + 2] > 200 && pixels[i + 1] < 90 && pixels[i + 3] > 200;
            }
            var (w, h) = (bordered.ActualWidth, bordered.ActualHeight);
            ctx.Expect(IsRed(2, h / 2) && IsRed(w - 2, h / 2) && IsRed(w / 2, 2) && IsRed(w / 2, h - 2) && !IsRed(7, h / 2) && !IsRed(w / 2, h - 7),
                "layout.measured: a border should be 4 wide at each edge, and no wider");
            var edge = ctx.BoundsOfText("Edge") ?? default;
            var outer = ctx.BoundsOf(bordered);
            ctx.Expect(Near(edge.Left - outer.Left, 10) && Near(outer.Right - edge.Right, 10), $"layout.measured: a border should take no room ({edge.Left - outer.Left:F0} instead of 10 to the text)");
        }
        else ctx.Expect(false, "layout.measured: no view with a border");

        var round = Identified(ctx, "round");
        var disc = round is null ? null : AncestorsAndSelf(round).OfType<Border>().Select(b => b.Child).OfType<Border>().Prepend(round as Border).LastOrDefault(b => b?.Background is not null);
        var drawn = disc is null ? Windows.Foundation.Rect.Empty : ctx.BoundsOf(disc);
        ctx.Expect(disc is not null && Near(drawn.Width, 20) && Near(drawn.Height, 20) && Near(drawn.Left + drawn.Width / 2, ctx.BoundsOf(round!).Left + 30) && Near(disc.CornerRadius.TopLeft, 10, 0.5),
            $"layout.measured: a circle in a room of 60 by 20 should be 20 wide, in the middle, not {Text(drawn)}");

        await ctx.InvokeButtonAsync("Modifier 0");
        await ctx.ExpectSoonAsync("Modifier 1", "layout.measured: a ViewModifier should keep a state of its own");
        ctx.Expect(ctx.BoundsOfText("Counted") is { } counted && ctx.BoundsOfText("Modifier 1") is { } counter && counter.Left > counted.Right,
            "layout.measured: a ViewModifier's body should be around its content");

        var (one, two) = (At("first of two"), At("second of two"));
        ctx.Expect(Near(two.Left, one.Right + 5) && two.Top < one.Bottom, $"layout.measured: an AnyLayout of a row should lay a row, not {Text(one)} | {Text(two)}");
        await ctx.InvokeButtonAsync("Kept 0");
        await ctx.InvokeButtonAsync("Turn");
        await Task.Delay(300);
        (one, two) = (At("first of two"), At("second of two"));
        ctx.Expect(Near(two.Top, one.Bottom + 5) && Near(two.Left, one.Left), $"layout.measured: an AnyLayout should turn its row into a column, not {Text(one)} | {Text(two)}");
        ctx.Expect(ctx.HasText("Kept 1"), "layout.measured: the views of an AnyLayout should keep their state");

        // Places in the row: 0, 100 and 200, moved, twice as wide and leaning about the top left corner.
        var row = At("shifted").Left - 12;
        var (shifted, doubled, leaning) = (At("shifted"), At("doubled"), At("leaning"));
        ctx.Expect(Near(doubled.Left, row + 100) && Near(doubled.Width, 80) && Near(doubled.Height, 30) && Near(shifted.Top, doubled.Top + 4) && Near(shifted.Width, 40),
            $"layout.measured: transformEffect should move and enlarge from the top left corner, not {Text(shifted)} | {Text(doubled)}");
        ctx.Expect(Near(leaning.Left, row + 200) && Near(leaning.Width, 50) && Near(leaning.Height, 20), $"layout.measured: transformEffect should lean a view, not {Text(leaning)}");

        var gives = ctx.TextBlockWith("This one gives way to the other");
        var stays = ctx.TextBlockWith("This one stays whole");
        ctx.Expect(gives is not null && stays is { IsTextTrimmed: false } && gives.IsTextTrimmed && ctx.BoundsOf(stays).Right - ctx.BoundsOf(gives).Left <= 221,
            $"layout.measured: the text of higher priority should stay whole and the other one be cut ({stays?.ActualWidth:F0} and {gives?.ActualWidth:F0} of 220)");

        var halves = Enumerable.Range(0, 2).Select(i => At($"half {i}")).ToList();
        ctx.Expect(Near(halves[0].Width, 100) && Near(halves[1].Left, halves[0].Left + 110), $"layout.measured: two of a container's width of 210 should be 100 wide each, not {Text(halves[0])} | {Text(halves[1])}");

        var widest = ctx.BoundsOfText("The longest of them") ?? default;
        ctx.Expect(widest.Width > 60 && Near(At("as wide as the widest").Width, widest.Width, 1.5), $"layout.measured: a preference should carry the widest text's {widest.Width:F0} up, not {At("as wide as the widest").Width:F0}");

        double? Filled() => Identified(ctx, "gauge") is { } gauge ? VisualTreeDump.Walk(gauge).OfType<ProgressBar>().Select(b => (double?)((b.Value - b.Minimum) / (b.Maximum - b.Minimum))).FirstOrDefault() : null;
        ctx.Expect(Filled() is { } at && Near(at, 0.125, 0.005), $"layout.measured: a gauge should be filled to an eighth, not {Filled()}");
        await ctx.InvokeButtonAsync("Fill");
        await Task.Delay(300);
        ctx.Expect(Filled() is { } then && Near(then, 0.75, 0.005) && ctx.HasText("Level"), $"layout.measured: a gauge should follow its value to three quarters, not {Filled()}");
        await ctx.CaptureAsync("end");
    }

    /// <summary>TepPassagesDemoView: where views are while they come, go and move.</summary>
    private static async Task CheckPassagesAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        // The places of the views in each frame until they rest.
        async Task<Dictionary<string, List<(Windows.Foundation.Rect Box, double Opacity)>>> WatchAsync(string button, int milliseconds, params string[] ids)
        {
            var seen = ids.ToDictionary(id => id, _ => new List<(Windows.Foundation.Rect, double)>());
            void OnRendering(object? sender, object e)
            {
                foreach (var id in ids)
                    if (Identified(ctx, id) is { } view) seen[id].Add((DrawnAt(ctx, id), AncestorsAndSelf(view).Aggregate(1.0, (all, v) => all * v.Opacity)));
            }
            await ctx.InvokeButtonAsync(button);
            Microsoft.UI.Xaml.Media.CompositionTarget.Rendering += OnRendering;
            await Task.Delay(milliseconds);
            Microsoft.UI.Xaml.Media.CompositionTarget.Rendering -= OnRendering;
            return seen;
        }
        bool Near(double a, double b, double by = 1.5) => Math.Abs(a - b) <= by;

        var beat = int.Parse(ctx.Find<TextBlock>(t => t.Text.StartsWith("Beat "))!.Text[5..]);
        await Task.Delay(1500);
        var later = int.Parse(ctx.Find<TextBlock>(t => t.Text.StartsWith("Beat "))!.Text[5..]);
        ctx.Expect(later - beat is >= 4 and <= 8, $"motion.measured: a timeline of 4 a second should go on by 6 in 1.5 s, not {later - beat}");

        string[] ids = ["moved in", "offset in", "grown in", "one way"];
        var coming = await WatchAsync("Pass", 1500, ids);
        await ctx.CaptureAsync("shown");
        foreach (var id in ids) ctx.Expect(coming[id].Count > 10, $"motion.measured: '{id}' should show while it comes ({coming[id].Count} frames)");
        if (ids.All(id => coming[id].Count > 10))
        {
            double Widest(string id, Func<Windows.Foundation.Rect, double> place) => coming[id].Max(s => Math.Abs(place(s.Box) - place(coming[id][^1].Box)));
            int Steps(string id, Func<Windows.Foundation.Rect, double> place) => coming[id].Select(s => Math.Round(place(s.Box), 1)).Distinct().Count();
            ctx.Expect(Widest("moved in", b => b.Left) is > 60 and < 82 && Steps("moved in", b => b.Left) > 10, $"motion.measured: .move(edge: .leading) should come from 80 to the left, not {Widest("moved in", b => b.Left):F0} in {Steps("moved in", b => b.Left)} steps");
            ctx.Expect(Widest("offset in", b => b.Top) is > 30 and < 42 && Steps("offset in", b => b.Top) > 10, $"motion.measured: .offset should come from 40 below, not {Widest("offset in", b => b.Top):F0}");
            ctx.Expect(coming["grown in"].Min(s => s.Box.Width) < 40 && Near(coming["grown in"][^1].Box.Width, 80) && Widest("grown in", b => b.Left) < 2, $"motion.measured: .scale should grow from its anchor, a corner (from {coming["grown in"].Min(s => s.Box.Width):F0}, corner moved {Widest("grown in", b => b.Left):F0})");
            ctx.Expect(Widest("one way", b => b.Top) is > 30 and < 42 && Near(coming["one way"][^1].Opacity, 1, 0.01), $"motion.measured: an asymmetric transition should come from the bottom, not from {Widest("one way", b => b.Top):F0}");
        }
        var leaving = await WatchAsync("Pass", 1500, ids);
        foreach (var id in ids) ctx.Expect(leaving[id].Count > 10 && Identified(ctx, id) is null, $"motion.measured: '{id}' should show while it leaves, and be gone then ({leaving[id].Count} frames)");
        if (leaving["one way"].Count > 10 && leaving["moved in"].Count > 10)
        {
            var (start, end) = (leaving["one way"][0].Box, leaving["one way"][^1]);
            ctx.Expect(Near(start.Top, end.Box.Top) && end.Opacity < 0.4, $"motion.measured: an asymmetric transition should leave by fading in its place (moved {end.Box.Top - start.Top:F0}, opacity {end.Opacity:F2})");
            ctx.Expect(leaving["moved in"][0].Box.Left - leaving["moved in"][^1].Box.Left > 60, $"motion.measured: .move(edge: .leading) should leave to the left, not {leaving["moved in"][0].Box.Left - leaving["moved in"][^1].Box.Left:F0}");
        }

        var (phases, keys) = (DrawnAt(ctx, "phases").Left, DrawnAt(ctx, "keys").Left);
        var run = await WatchAsync("Run", 1800, "phases", "keys");
        // A busy computer may not draw the frame in which they turn round.
        ctx.Expect(run["phases"].Max(s => s.Box.Left) - phases is > 60 and < 84 && Near(run["phases"][^1].Box.Left, phases) && run["phases"].Select(s => Math.Round(s.Box.Left)).Distinct().Count() > 10,
            $"motion.measured: phases should go 80 to the right and back, not {run["phases"].Max(s => s.Box.Left) - phases:F0} and {run["phases"][^1].Box.Left - phases:F0}");
        ctx.Expect(run["keys"].Max(s => s.Box.Left) - keys is > 95 and < 128 && Near(run["keys"][^1].Box.Left, keys + 30) && run["keys"].Select(s => Math.Round(s.Box.Left)).Distinct().Count() > 10,
            $"motion.measured: keyframes should go 120 to the right and end at 30, not {run["keys"].Max(s => s.Box.Left) - keys:F0} and {run["keys"][^1].Box.Left - keys:F0}");

        var from = DrawnAt(ctx, "at the left");
        var swap = await WatchAsync("Swap", 1500, "at the right");
        var way = swap["at the right"];
        ctx.Expect(way.Count > 10 && way.Min(s => s.Box.Left) < from.Left + 80 && Near(way[^1].Box.Width, 80) && way[^1].Box.Left > from.Left + 400 && way.Select(s => Math.Round(s.Box.Left)).Distinct().Count() > 10,
            $"motion.measured: a view of the same geometry should start where the other one was, {from.Left:F0}, not at {(way.Count > 0 ? way.Min(s => s.Box.Left) : -1):F0}, and end in its own place");
    }

    /// <summary>TepDrawingDemoView: Canvas, Radial/Angular/Mesh gradients, glass/blur/transforms, layoutPriority, ViewThatFits, GeometryReader, containerRelativeFrame.</summary>
    private static async Task CheckDrawingAsync(HarnessContext ctx)
    {
        ctx.ExpectText("Drawing & Layout Conformance");
        ctx.Expect(ctx.TepElements().OfType<Canvas>().Count() >= 3, "drawing.canvas: expected Canvas + AngularGradient + MeshGradient native Canvases");
        // drawing.canvas: each command draws its path as one shape: a rounded rect, an outline and a closed curve.
        var drawn = ctx.TepElements().OfType<Canvas>()
            .Select(c => c.Children.OfType<Microsoft.UI.Xaml.Shapes.Path>().ToList()).FirstOrDefault(p => p.Count == 3);
        ctx.Expect(drawn is not null && drawn[0].Fill is not null && drawn[1].Fill is null && drawn[1].Stroke is not null,
            "drawing.canvas: expected a filled, a stroked and a filled path");
        if (drawn?[2] is { Fill: not null, Data: Microsoft.UI.Xaml.Media.PathGeometry peak })
        {
            var box = peak.Bounds;
            ctx.Expect(peak.Figures[0].IsClosed && Math.Abs(box.Left - 70) < 1 && Math.Abs(box.Top - 16) < 1 && Math.Abs(box.Bottom - 44) < 1,
                $"drawing.canvas: the closed curve should fill its outline, got {box}");
        }
        else ctx.Expect(false, "drawing.canvas: a closed path should be filled");
        ctx.ExpectText("Glass Card");
        ctx.ExpectText("Soft Blur");
        ctx.ExpectText("Transformed");
        ctx.ExpectText("Priority High");
        ctx.ExpectText("Fits Compact");
        ctx.ExpectText("Relative Box");
        ctx.Expect(ctx.Find<TextBlock>(tb => tb.Text.StartsWith("Viewport:", StringComparison.Ordinal)) is not null,
            "drawing.geometry-reader: expected GeometryReader Viewport text");
        await CheckFirstFrameSizedAsync(ctx);
        await CheckReaderKeepsItsSizeAsync(ctx);
    }

    /// <summary>drawing.reader-size: a reader is as large as its place, also if its content was made for a larger one.</summary>
    private static async Task CheckReaderKeepsItsSizeAsync(HarnessContext ctx)
    {
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Reader", store, new SentMessages());
        store.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "form", "fillMaxWidth": true, "fillMaxHeight": true } },
                { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "geometry", "fillMaxWidth": true, "height": 80 } },
                { "op": "create", "handle": 3, "widget": { "kind": "canvas", "width": 5000, "height": 80 } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "setRoot", "handle": 1 }] }
            """);
        window.Activate();
        await Task.Delay(500);
        var width = window.Renderer.TryGetElement(2, out var reader) && reader is FrameworkElement read ? read.ActualWidth : -1;
        var room = window.RootHost.ActualWidth;
        // A form's row is on a card: 16 to the card, and 16 in it.
        ctx.Expect(width > 0 && Math.Abs(width + 64 - room) <= 2, $"drawing.reader-size: the reader should fit in {room} with the insets of a row, but is {width} wide");
        window.Close();
    }

    /// <summary>
    /// scenes.first-frame.sized: a reader isn't drawn before the app has had its size, and a window
    /// isn't on the screen without it, also when the app is busy as it opens.
    /// </summary>
    private static async Task CheckFirstFrameSizedAsync(HarnessContext ctx)
    {
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Second", store, new SentMessages());
        store.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "geometry", "fillMaxWidth": true, "fillMaxHeight": true } },
                { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "geometry", "fillMaxWidth": true, "fillMaxHeight": true } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Sized" } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "setRoot", "handle": 1 }] }
            """);
        var (shown, shownWithout, steps) = (false, false, 0);
        void Look()
        {
            if (shown || HarnessApp.IsCloaked(window)) return;
            shown = true;
            shownWithout = new ulong[] { 1, 2 }.Any(handle => !window.Renderer.TryGetElement(handle, out var reader) ||
                !Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementVisual(reader).IsVisible);
        }
        // The updates of an app that loads its data: each queues the next, for most of a second.
        void Work()
        {
            Look();
            Thread.Sleep(60);
            if (++steps < 15) window.DispatcherQueue.TryEnqueue(Work);
        }
        window.RootHost.Loaded += (_, _) => window.DispatcherQueue.TryEnqueue(Work);
        window.Activate();
        for (var i = 0; i < 300 && !(shown && steps == 15); i++) { Look(); await Task.Delay(10); }
        ctx.Expect(shown && !shownWithout, $"scenes.first-frame.sized: the window should show with its sized view (shown {shown}, without it {shownWithout})");
        window.Close();
    }

    [DllImport("user32.dll")] private static extern bool OpenClipboard(nint window);
    [DllImport("user32.dll")] private static extern bool EmptyClipboard();
    [DllImport("user32.dll")] private static extern nint SetClipboardData(uint format, nint memory);
    [DllImport("user32.dll")] private static extern bool CloseClipboard();
    [DllImport("user32.dll")] private static extern bool IsClipboardFormatAvailable(uint format);

    /// <summary>TepClipboardImagesDemoView, on the system's clipboard.</summary>
    private static async Task CheckClipboardImagesAsync(HarnessContext ctx)
    {
        // scenes.clipboard-images: images go to other programs and come from them.
        const string QuitAfter = "TEPUI_HARNESS_COPIES";
        if (Environment.GetEnvironmentVariable(QuitAfter) is { } only) // another copy's helper, see below
        {
            await ctx.InvokeButtonAsync(only);
            return;
        }
        var held = Clipboard.GetContent();
        var before = held.Contains(StandardDataFormats.Text) ? await held.GetTextAsync() : "";
        if (Environment.GetEnvironmentVariable("CI") is null && before == "" && held.AvailableFormats.Any(f => f != StandardDataFormats.Text))
        {
            ctx.Expect(false, "scenes.clipboard-images: there is something on the clipboard that this check can't put back: empty it first");
            return;
        }
        const uint Bitmap = 8; // CF_DIB
        async Task ExpectFoundAsync(string text)
        {
            await ctx.InvokeButtonAsync("Look");
            ctx.ExpectText("Found " + text);
        }
        try
        {
            // What an app copied is there after it has quit.
            foreach (var (button, left) in new[] { ("Copy text", StandardDataFormats.Text), ("Copy image", "PNG") })
            {
                var folder = Directory.CreateTempSubdirectory("tepui-copies-");
                var start = new ProcessStartInfo(Environment.ProcessPath!, new[] { "--scenario", "clipboardimages", "--out", folder.FullName }) { UseShellExecute = false };
                start.Environment[QuitAfter] = button;
                using var helper = Process.Start(start)!;
                await helper.WaitForExitAsync();
                folder.Delete(recursive: true);
                var kept = Clipboard.GetContent().AvailableFormats;
                ctx.Expect(kept.Contains(left), $"scenes.clipboard-images: '{button}' should outlive the app, which left '{string.Join(", ", kept)}'");
            }

            await ctx.InvokeButtonAsync("Copy image");
            var formats = Clipboard.GetContent().AvailableFormats;
            ctx.Expect(formats.Contains("PNG") && IsClipboardFormatAvailable(Bitmap), $"scenes.clipboard-images: other programs should get a PNG file and a bitmap, not {string.Join(", ", formats)}");
            await ExpectFoundAsync("8 by 4, true, no text");
            await ctx.InvokeButtonAsync("Copy text");
            await ExpectFoundAsync("no image, false, words");

            // As an older program copies: only a bitmap, here of three by two.
            var picture = new byte[40 + 2 * 12];
            (picture[0], picture[4], picture[8], picture[12], picture[14]) = (40, 3, 2, 1, 24);
            var memory = Marshal.AllocHGlobal(picture.Length); // the clipboard's from then on
            Marshal.Copy(picture, 0, memory, picture.Length);
            ctx.Expect(OpenClipboard(0) && EmptyClipboard() && SetClipboardData(Bitmap, memory) != 0 && CloseClipboard(), "scenes.clipboard-images: the bitmap could not be copied");
            await ExpectFoundAsync("3 by 2, true, no text");
            await ctx.InvokeButtonAsync("Paste");
            bool HasImage() => ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == "Pasted image") is not null;
            for (var i = 0; i < 40 && !HasImage(); i++) await Task.Delay(50);
            ctx.Expect(HasImage(), "scenes.clipboard-images: the paste button should give the image");
        }
        finally
        {
            // The machine's owner may be using it.
            var package = new DataPackage();
            package.SetText(before);
            if (before == "") Clipboard.Clear(); else { Clipboard.SetContent(package); Clipboard.Flush(); }
        }
    }

    /// <summary>
    /// TepViewPicturesDemoView: ImageRenderer draws before the window is open and in a click, and a canvas has its symbols.
    /// What the windows tell the app while it waits for a picture comes after it.
    /// </summary>
    private static async Task CheckViewPicturesAsync(HarnessContext ctx)
    {
        IEnumerable<string> Texts() => ctx.All().OfType<TextBlock>().Select(t => t.Text);
        void Wrong(string when)
        {
            foreach (var text in Texts().Where(t => t.StartsWith($"Wrong {when}"))) ctx.Expect(false, text);
        }
        Wrong("before the window");
        ctx.Expect(ctx.TextBlockWith("All as it should be before the window") is not null, "The first pictures are missing");
        // Its timer goes off while a picture is drawn.
        var count = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Count")!;
        var peer = new Microsoft.UI.Xaml.Automation.Peers.ButtonAutomationPeer(count);
        var clicks = 0;
        var timer = ctx.Root.DispatcherQueue.CreateTimer();
        timer.Interval = TimeSpan.FromMilliseconds(20);
        timer.Tick += (_, _) =>
        {
            clicks++;
            peer.Invoke();
        };
        timer.Start();
        var clock = Stopwatch.StartNew();
        await ctx.InvokeButtonAsync("Draw");
        while (!Texts().Any(t => t.Contains("in a click")) && clock.ElapsedMilliseconds < 20_000) await Task.Delay(20);
        timer.Stop();
        Console.WriteLine($"viewpictures: drawn after {clock.ElapsedMilliseconds} ms, {clicks} clicks meanwhile");
        await Task.Delay(300);
        Wrong("in a click");
        ctx.Expect(ctx.TextBlockWith("All as it should be in a click") is not null, "The pictures of the click are missing");
        var said = Texts().FirstOrDefault(t => t.StartsWith("Counted")) ?? "";
        ctx.Expect(clicks > 3, $"Only {clicks} clicks came while it was drawing");
        ctx.Expect(said == $"Counted {clicks}, drawn then task", $"{clicks} clicks and a task should wait for the pictures: {said}");
        clock.Restart();
        await ctx.InvokeButtonAsync("Draw later");
        while (!Texts().Any(t => t.Contains("in a task")) && clock.ElapsedMilliseconds < 20_000) await Task.Delay(20);
        Wrong("in a task");
        ctx.Expect(ctx.TextBlockWith("All as it should be in a task") is not null, "The pictures of the task are missing");
        // From a real press XAML is still handling the mouse or the key while it has to draw.
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "viewpictures: the harness window is not in the foreground, so nothing was pressed"); return; }
        string Pressed() => Texts().First(t => t.StartsWith("Pressed: ", StringComparison.Ordinal))["Pressed: ".Length..];
        async Task DrawsAsync(string what, Func<Task> press)
        {
            var before = Pressed();
            clock.Restart();
            await press();
            while (Pressed() == before && clock.ElapsedMilliseconds < 5_000) await Task.Delay(20);
            var news = Pressed()[before.Length..].TrimStart(',', ' ');
            Console.WriteLine($"viewpictures: {what}: {news} after {clock.ElapsedMilliseconds} ms");
            ctx.Expect(news == "drawn", $"viewpictures: a picture for {what} should be 'drawn', not '{news}'");
        }
        async Task ClickAsync(string text)
        {
            var target = ctx.AllIncludingPopups().OfType<TextBlock>().LastOrDefault(t => t.Text == text && t.ActualWidth > 0);
            if (target is null) { ctx.Expect(false, $"viewpictures: '{text}' isn't there"); return; }
            await mouse.MoveAsync(target.TransformToVisual(ctx.Root).TransformPoint(new(target.ActualWidth / 2, target.ActualHeight / 2)));
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
            await Task.Delay(400);
        }
        await DrawsAsync("a click", () => ClickAsync("Press"));
        await DrawsAsync("the space bar", () => ctx.PressKeyAsync(Windows.System.VirtualKey.Space));
        await DrawsAsync("Return", () => ctx.PressKeyAsync(Windows.System.VirtualKey.Enter));
        await DrawsAsync("a shortcut", () => ctx.PressKeyAsync(Windows.System.VirtualKey.D, withControl: true, withShift: true));
        await DrawsAsync("a tap", () => ClickAsync("Tap"));
        await DrawsAsync("a key", async () =>
        {
            await ClickAsync("Keys");
            await ctx.PressKeyAsync(Windows.System.VirtualKey.K);
        });
        // The mouse goes on moving meanwhile.
        using (var stop = new CancellationTokenSource())
        {
            var target = ctx.All().OfType<TextBlock>().First(t => t.Text == "Shortcut");
            var middle = target.TransformToVisual(ctx.Root).TransformPoint(new(target.ActualWidth / 2, target.ActualHeight / 2));
            await mouse.MoveAsync(middle);
            var moves = mouse.ShakeAsync(stop.Token);
            await DrawsAsync("a shortcut while the mouse moves", () => ctx.PressKeyAsync(Windows.System.VirtualKey.D, withControl: true, withShift: true));
            stop.Cancel();
            await moves;
        }
        await DrawsAsync("a menu", async () =>
        {
            await ClickAsync("Menu");
            await ClickAsync("In the menu");
        });
        await DrawsAsync("a switch", async () =>
        {
            var target = ctx.Find<ToggleSwitch>(_ => true)!;
            await mouse.MoveAsync(target.TransformToVisual(ctx.Root).TransformPoint(new(target.ActualWidth / 2, target.ActualHeight / 2)));
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
        });
    }

    /// <summary>
    /// TepRealPressesDemoView, with the real mouse and keyboard: other checks have UI Automation press, which passes by the pointer,
    /// the focus and what lies over a control. Each click writes one value, and once.
    /// </summary>
    private static async Task CheckRealPressesAsync(HarnessContext ctx)
    {
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "realpresses: the harness window is not in the foreground, so the mouse was not used"); return; }

        string Written() => ctx.All().OfType<TextBlock>().First(t => t.Text.StartsWith("Written: ", StringComparison.Ordinal)).Text["Written: ".Length..];
        FrameworkElement? Shown(string text) => ctx.AllIncludingPopups().OfType<TextBlock>().LastOrDefault(t => t.Text == text && t.ActualWidth > 0);
        async Task ClickAsync(FrameworkElement? target, string what)
        {
            if (target is null) { ctx.Expect(false, $"realpresses: {what} isn't there"); return; }
            await mouse.MoveAsync(target.TransformToVisual(ctx.Root).TransformPoint(new(target.ActualWidth / 2, target.ActualHeight / 2)));
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
            await Task.Delay(400);
        }
        async Task ExpectAsync(string what, string wrote, Func<Task> act)
        {
            var before = Written();
            await act();
            var news = Written()[before.Length..].TrimStart(',', ' ');
            ctx.Expect(news == wrote, $"realpresses: {what} should write '{wrote}', not '{news}'");
        }
        Task PressAsync(string text) => ClickAsync(Shown(text), $"'{text}'");
        bool IsOpen(string text) => ctx.PopupHasText(text);

        await ExpectAsync("a click on a tab", "tab two", () => PressAsync("Tab two"));
        ctx.ExpectText("Page two");
        await ExpectAsync("a click on the tab that is shown", "", () => PressAsync("Tab two"));
        await ExpectAsync("a click on a row", "row second", () => PressAsync("Second row"));
        await ExpectAsync("a click on a segment", "part right", () => PressAsync("Right part"));
        await ExpectAsync("a choice in a menu picker", "size large", async () =>
        {
            await PressAsync("Small size");
            await PressAsync("Large size");
        });
        await ExpectAsync("a click on a switch", "switch true", () => ClickAsync(ctx.Find<ToggleSwitch>(_ => true), "the switch"));
        await ExpectAsync("a click on a stepper", "count 1", () => ClickAsync(ctx.Find<RepeatButton>(b => b.Name == "UpSpinButton" || b.Name.Contains("Up")), "the stepper's button"));

        await ExpectAsync("a click on an alert's button", "removed", async () =>
        {
            await PressAsync("Open alert");
            await PressAsync("Remove");
        });
        ctx.Expect(!IsOpen("Remove it?"), "realpresses: a click on its button should close the alert");
        await ExpectAsync("Escape in an alert", "kept", async () =>
        {
            await PressAsync("Open alert");
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
            await Task.Delay(400);
        });
        ctx.Expect(!IsOpen("Remove it?"), "realpresses: Escape should close the alert");
        await ExpectAsync("Cancel in an alert that only has a button to erase", "", async () =>
        {
            await PressAsync("Open warning");
            await PressAsync("Cancel");
        });
        ctx.Expect(!IsOpen("Erase all?"), "realpresses: Cancel should close the alert");

        await ExpectAsync("a click on a choice", "chose last", async () =>
        {
            await PressAsync("Open choices");
            await PressAsync("The last");
        });
        ctx.Expect(!IsOpen("Which one?"), "realpresses: a choice should close the dialog");
        await ExpectAsync("Cancel in a confirmation dialog", "", async () =>
        {
            await PressAsync("Open choices");
            await PressAsync("Cancel");
        });
        ctx.Expect(!IsOpen("Which one?"), "realpresses: Cancel should close the dialog");

        await ExpectAsync("Escape in a sheet with nothing but a text", "sheet closed", async () =>
        {
            await PressAsync("Open sheet");
            ctx.Expect(IsOpen("Only words here"), "realpresses: the sheet should open");
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
            await Task.Delay(500);
        });
        ctx.Expect(!IsOpen("Only words here"), "realpresses: Escape should close the sheet");
        if (ctx.OpenDialog() is { } left) left.Hide();

        await ExpectAsync("a click in a popover", "in popover", async () =>
        {
            await PressAsync("Open popover");
            await PressAsync("In popover");
        });
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
        await Task.Delay(400);
        ctx.Expect(!IsOpen("In popover"), "realpresses: Escape should close the popover");
        await ExpectAsync("a click in a menu", "in menu", async () =>
        {
            await PressAsync("Open menu");
            await PressAsync("In menu");
        });

        // The keyboard comes back to where it was, so that it goes on without the mouse.
        await PressAsync("Open choices");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
        await Task.Delay(500);
        var focused = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        ctx.Expect(focused is Button back && VisualTreeDump.TextOf(back) == "Open choices", $"realpresses: the button that opened the dialog should have the keyboard again, not {focused?.GetType().Name ?? "nothing"}");
    }

    /// <summary>TepGesturesDemoView: @Observable, .onAppear, .onChange, .task, onTapGesture, DragGesture, MagnificationGesture, @Namespace/.matchedGeometryEffect, @FocusState, @AppStorage, TimelineView.</summary>
    private static async Task CheckGesturesAsync(HarnessContext ctx)
    {
        ctx.ExpectText("Gestures & Lifecycle Conformance");
        for (var i = 0; i < 20 && ctx.TextBlockWith("Appeared: yes | Task: ready") is null; i++)
        {
            await Task.Delay(50);
        }
        ctx.ExpectText("Appeared: yes | Task: ready");

        await ctx.InvokeButtonAsync("Bump Observable");
        ctx.ExpectText("Observable: 1 | Change: count=1");

        var tapHost = ctx.Find<TepWinUI.Host.TepTapGestureHost>(_ => true);
        ctx.Expect(tapHost is not null, "gestures.tap: expected TepTapGestureHost");
        if (tapHost is not null) await ctx.InvokeAsync(tapHost, "Tap Target");
        ctx.ExpectText("Tap Target: 1");

        ctx.ExpectText("Hero Badge");
        ctx.ExpectText("Timeline Ready");
        ctx.Expect(ctx.Find<ToggleSwitch>(_ => true) is not null, "gestures.appstorage-toggle: expected ToggleSwitch");
    }

    /// <summary>TepStateFlowDemoView: @StateObject, @ObservedObject, @EnvironmentObject, @SceneStorage, @FocusedValue, @FocusedBinding, PreferenceKey, .onDisappear, .onReceive, .onSubmit, .onLongPressGesture, .onKeyPress, openURL, layoutDirection, ViewModifier, ToggleStyle.</summary>
    private static async Task CheckStateFlowAsync(HarnessContext ctx)
    {
        ctx.ExpectText("State & Data Flow Conformance");
        ctx.ExpectText("Observed: 0 | EnvObj: 0");
        ctx.ExpectText("Focused: ActiveDoc | Flag: on");
        ctx.ExpectText("Scene: draft | Pref: ready");

        await ctx.InvokeButtonAsync("Bump StateObject");
        ctx.ExpectText("Observed: 1 | EnvObj: 1");
        ctx.ExpectText("Scene: saved-1 | Pref: ready");
        ctx.ExpectText("Disappeared: no | Received: 1");

        await ctx.InvokeButtonAsync("Toggle Transient");
        ctx.ExpectText("Disappeared: yes | Received: 1");

        // stateflow.incoming-link: a link from another program reaches .onOpenURL and shows at once.
        ctx.ExpectText("Link: none");
        TepWinUI.Core.TepWinUINativeBridge.DeliverOpenUrl("sample://item/1?q=a%20b");
        await Task.Delay(300);
        ctx.ExpectText("Link: sample://item/1?q=a%20b");

        ctx.Expect(ctx.Find<CheckBox>(_ => true) is not null, "stateflow.checkbox-toggle: expected native CheckBox");
        ctx.Expect(ctx.Find<Microsoft.UI.Xaml.Controls.Primitives.ToggleButton>(_ => true) is not null, "stateflow.button-toggle: expected native ToggleButton");

        // stateflow.toggle-label: a Toggle with its own label view keeps its switch or box beside
        // the label, also after a change, and is read out by the label's text.
        foreach (var state in new[] { "on", "off" })
        {
            var toggleSwitch = ctx.Find<ToggleSwitch>(s => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(s) == $"Switch {state}");
            var labeledBox = ctx.Find<CheckBox>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == $"Box {state}");
            ctx.Expect(toggleSwitch is not null && labeledBox is not null, $"stateflow.toggle-label: the switch and box should be there, named by their labels ({state})");
            if (toggleSwitch is null || labeledBox is null) return;
            ctx.Expect(toggleSwitch.IsOn == (state == "on") && labeledBox.IsChecked == toggleSwitch.IsOn, $"stateflow.toggle-label: both should show {state}");
            ctx.Expect(ctx.BoundsOfText($"Switch {state}") is { } label && label.Right <= ctx.BoundsOf(toggleSwitch).Left, "stateflow.toggle-label: the label should be before the switch");
            ctx.ExpectText($"Box {state}");
            if (state == "on")
            {
                toggleSwitch.IsOn = false;
                await Task.Delay(300);
            }
        }
    }

    /// <summary>A Form scrolls and insets its rows (TepFormDemoView, docs/conformance/containers.md).</summary>
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_formcards_session();

    /// <summary>TepFormCardsDemoView: containers.form-cards, and what has a surface of its own or asks for none.</summary>
    private static async Task CheckFormCardsAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("first");
        FrameworkElement? Card(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null and not TepListRow { IsCard: true }) at = VisualTreeHelper.GetParent(at);
            return at as FrameworkElement;
        }
        static Windows.UI.Color? ColorOf(FrameworkElement? card) => ((card as Grid)?.Background as SolidColorBrush)?.Color;
        var (reminders, units, whole, sheet) = (Card("Reminders"), Card("Units"), Card("Whole row"), Card("With a sheet"));
        ctx.Expect(reminders is not null && units is not null && whole is not null && sheet is not null, "containers.form-cards: a switch, a picker, a plain button and a row with a sheet should be on cards");
        ctx.Expect(Card("On the page") is null && Card("Details") is null && Card("Add a row") is null, "containers.form-cards: a clear row, a group and a button should be on no card");
        ctx.Expect(ColorOf(Card("Colored")) is { A: 255 } own && own != ColorOf(reminders), "containers.form-cards: a row's own background should be that of its card");
        if (reminders is null || units is null) return;
        var (first, second) = (ctx.BoundsOf(reminders), ctx.BoundsOf(units));
        ctx.Expect(first.Height is >= 47 and <= 51 && second.Height is >= 47 and <= 51 && Math.Abs(second.Top - first.Bottom - 4) <= 1,
            $"containers.form-cards: cards should be 48 high and 4 apart ({first.Height:F0}, {second.Height:F0}, {second.Top - first.Bottom:F1})");
        var choice = ctx.Find<ComboBox>(_ => true);
        ctx.Expect(choice is not null && ctx.BoundsOf(choice).Left > first.Left + first.Width / 2 && Math.Abs(first.Right - ctx.BoundsOf(choice).Right - 16) <= 1 && choice.Header is null &&
            Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(choice) == "Units", "containers.form-cards: a picker should be at the end of its card, with its title at the start and as its name");
        // A link to a page is a card too, and can be pressed anywhere.
        var link = ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains("Profile") == true);
        ctx.Expect(link is not null && Math.Abs(ctx.BoundsOf(link).Left - first.Left) <= 1 && Math.Abs(ctx.BoundsOf(link).Right - first.Right) <= 1 && Math.Abs(first.Top - ctx.BoundsOf(link).Bottom - 4) <= 1 &&
            VisualTreeDump.Walk(link).OfType<FontIcon>().Any(i => ctx.BoundsOf(i).Right > first.Right - 32), "containers.form-cards: a link should be as wide as the cards, with an arrow at its end");
        ctx.Expect(link is not null && Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(link)?.GetName() == "Profile", "containers.form-cards: a link should be called by its title");
        await ctx.InvokeButtonAsync("Add a row");
        await ctx.ExpectSoonAsync("One more", "containers.form-cards: a row should come");
        await Task.Delay(200);
        ctx.Expect(Card("One more") is not null && Card("With a sheet") is not null, "containers.form-cards: a row that comes later should be on a card, and the others stay");
        if (Card("One more") is { } more && Card("With a sheet") is { } last)
            ctx.Expect(Math.Abs(ctx.BoundsOf(last).Top - ctx.BoundsOf(more).Bottom - 4) <= 1, $"containers.form-cards: a card with a sheet should be as near as others, not {ctx.BoundsOf(last).Top - ctx.BoundsOf(more).Bottom:F1}");
        await ctx.CaptureAsync("more");
        if (link is null) return;
        await ctx.InvokeAsync(link, "Profile");
        await ctx.ExpectSoonAsync("The profile", "containers.form-cards: the link should open its page");
    }

    private static async Task CheckFormAsync(HarnessContext ctx)
    {
        await Task.Delay(200);
        var scroller = ctx.Find<ScrollViewer>(_ => true);
        ctx.Expect(scroller is { ScrollableHeight: > 100 }, $"containers.form: a form taller than its window should scroll (scrollable {scroller?.ScrollableHeight:F0})");
        if (scroller is null) return;
        var edges = ctx.BoundsOf(scroller);
        var field = ctx.Find<TextBox>(_ => true);
        ctx.Expect(field is not null && Math.Abs(ctx.BoundsOf(field).Left - edges.Left - 32) <= 1 && Math.Abs(edges.Right - ctx.BoundsOf(field).Right - 32) <= 1,
            "containers.form: a text field should fill its card, 16 in from its edges");
        foreach (var text in new[] { "Owner", "Entry 0 of 0" })
        {
            ctx.Expect(ctx.BoundsOfText(text) is { } b && Math.Abs(b.Left - edges.Left - 32) <= 1, $"containers.form: '{text}' should start 16 from the edge of its card");
        }
        ctx.Expect(ctx.BoundsOfText("Nobody") is { } trailing && Math.Abs(edges.Right - trailing.Right - 32) <= 1, "containers.form: a row's trailing text should end 16 from the edge of its card");
        var save = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Save draft");
        ctx.Expect(save is { BorderThickness.Left: > 0 } && ctx.BoundsOf(save).Width < 200 && Math.Abs(ctx.BoundsOf(save).Left - edges.Left - 16) <= 1,
            "containers.form: a button should stay a bordered button at the leading edge");
        // containers.form-cards: each row is on a card, 4 from the next one. Buttons and the footer are on none.
        Windows.Foundation.Rect Card(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null && !(at is Grid { BorderThickness.Left: 1, CornerRadius.TopLeft: 4, Background: SolidColorBrush { Color.A: > 0 } })) at = VisualTreeHelper.GetParent(at);
            return at is FrameworkElement card ? ctx.BoundsOf(card) : default;
        }
        var (cityCard, countryCard) = (Card("City"), Card("Country of residence"));
        ctx.Expect(Math.Abs(cityCard.Left - edges.Left - 16) <= 1 && Math.Abs(edges.Right - cityCard.Right - 16) <= 1 && cityCard.Height is >= 47 and <= 50 && Math.Abs(countryCard.Top - cityCard.Bottom - 4) <= 1,
            $"containers.form-cards: rows should be on cards, 16 from the edges and 4 apart ({cityCard.Left:F0} to {cityCard.Right:F0}, {cityCard.Height:F0} high, {countryCard.Top - cityCard.Bottom:F1} apart)");
        ctx.Expect(Card("Drafts stay on this device.").Width == 0 && Card("Save draft").Width == 0, "containers.form-cards: a footer and a button should be on no card");
        // containers.form.labeled-fields: under one another they have one width, at the end of their
        // rows, whatever their labels. In a narrow window they give way to the labels.
        Windows.Foundation.Rect Field(string prompt) => ctx.Find<TextBox>(b => b.PlaceholderText == prompt) is { } box ? ctx.BoundsOf(box) : default;
        var (city, country) = (Field("The city"), Field("The country"));
        ctx.Expect(Math.Abs(city.Width - 240) <= 1 && Math.Abs(country.Width - 240) <= 1 && Math.Abs(edges.Right - city.Right - 32) <= 1 && Math.Abs(edges.Right - country.Right - 32) <= 1,
            $"containers.form.labeled-fields: both should be 240 wide and end 16 from the edge of their cards (from {city.Left:F0} and {country.Left:F0} to {city.Right:F0} and {country.Right:F0} in {edges.Right:F0})");
        // containers.form.field-titles: a field with a prompt has its title before it, also with text in it, and is named by it.
        foreach (var (title, titled) in new (string, FrameworkElement?)[] { ("Nickname", ctx.Find<TextBox>(b => b.PlaceholderText == "Short name")), ("Door code", ctx.Find<PasswordBox>(b => b.PlaceholderText == "Six digits")) })
        {
            var place = titled is null ? default : ctx.BoundsOf(titled);
            ctx.Expect(titled is not null && ctx.BoundsOfText(title) is { } before && Math.Abs(before.Left - edges.Left - 32) <= 1 && before.Right <= place.Left &&
                Math.Abs((before.Top + before.Bottom) - (place.Top + place.Bottom)) <= 4 && Math.Abs(place.Left - city.Left) <= 1 && Math.Abs(place.Right - city.Right) <= 1,
                $"containers.form.field-titles: '{title}' should be at the row's start, level with its field, and the field under the others ({place.Left:F0} to {place.Right:F0})");
            var name = titled is null ? null : Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(titled)?.GetName();
            ctx.Expect(name == title, $"containers.form.field-titles: the field should be called {title}, not {name}");
        }
        var labelWidth = ctx.BoundsOfText("Country of residence")?.Width;
        var size = ctx.Window!.AppWindow.Size;
        ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32((int)(320 * scroller.XamlRoot.RasterizationScale), size.Height));
        await Task.Delay(600);
        await ctx.CaptureAsync("narrow");
        var (narrow, label) = (Field("The country"), ctx.BoundsOfText("Country of residence") ?? default);
        ctx.Expect(Math.Abs(label.Width - (labelWidth ?? 0)) <= 1 && narrow.Left >= label.Right && narrow.Width is > 40 and < 200 && Math.Abs(ctx.BoundsOf(scroller).Right - narrow.Right - 32) <= 1,
            $"containers.form.labeled-fields: a narrow window should keep the label whole ({label.Width:F0} of {labelWidth:F0}) and the field in the row ({narrow.Left:F0} to {narrow.Right:F0})");
        ctx.Window.AppWindow.Resize(size);
        await Task.Delay(600);
        // containers.section-footer: a footer is a small, secondary note, level with the rows.
        var note = ctx.TextBlockWith("Drafts stay on this device.");
        var owner = ctx.TextBlockWith("Owner");
        ctx.Expect(note is not null && owner is not null && note.FontSize < owner.FontSize &&
            note.Foreground is SolidColorBrush noteBrush && owner.Foreground is SolidColorBrush rowBrush && noteBrush.Color != rowBrush.Color &&
            Math.Abs(ctx.BoundsOf(note).Left - edges.Left - 16) <= 1,
            $"containers.section-footer: the footer should be smaller and dimmer than the rows, and level with them (size {note?.FontSize}, rows {owner?.FontSize})");
        // An update lays the rows out again: their insets must not add up.
        await ctx.InvokeButtonAsync("Save draft");
        await ctx.InvokeButtonAsync("Save draft");
        ctx.Expect(ctx.BoundsOfText("Entry 0 of 2") is { } again && Math.Abs(again.Left - edges.Left - 32) <= 1, "containers.form: rows should keep their inset after an update");
        // present.group: every section stays when an alert is attached to the group they are in,
        // also one added later.
        var tops = new[] { "Plan", "Free", "Devices", "This computer", "Notice", "Saved to this computer" }.Select(t => ctx.BoundsOfText(t)?.Top).ToList();
        ctx.Expect(tops.All(t => t is not null) && tops.Zip(tops.Skip(1)).All(p => p.First < p.Second),
            $"present.group: the sections should follow each other ({string.Join(", ", tops.Select(t => t?.ToString("F0") ?? "missing"))})");
        // containers.form-typing: WinUI reports typing a moment later. An update of the field in
        // between (here its prompt changes) must not put the old text back.
        if (field is not null)
        {
            field.Text = "Typed";
            await ctx.InvokeButtonAsync("Save draft");
            await Task.Delay(200);
            ctx.Expect(field.Text == "Typed" && field.PlaceholderText == "Name, saved 3 times",
                $"containers.form-typing: an update must keep what was just typed (text '{field.Text}', prompt '{field.PlaceholderText}')");
            await ctx.InvokeButtonAsync("Clear name");
            await Task.Delay(200);
            ctx.Expect(field.Text.Length == 0, $"containers.form-typing: the app can still clear the field (text '{field.Text}')");
        }
        await ctx.CaptureAsync("form");
    }

    /// <summary>TepContainersDemoView: NavigationView, TabSection, inspector, refreshable, swipeActions, ScrollViewReader, OutlineGroup, HSplitView/VSplitView, EditButton/onDelete/onMove, LazyHStack, Layout/AnyLayout, CGAffineTransform, ignoresSafeArea, fullScreenCover, fileImporter, ShareLink.</summary>
    private static async Task CheckContainersAsync(HarnessContext ctx)
    {
        ctx.ExpectText("Containers & Layout Conformance");
        ctx.ExpectText("Transform tx: 12 | Refreshed: 0");
        ctx.ExpectText("Layout A");
        ctx.ExpectText("Layout B");
        ctx.ExpectText("Chip 0");
        ctx.ExpectText("Left Split");
        ctx.ExpectText("Top Right");
        ctx.ExpectText("Bottom Right");
        ctx.ExpectText("Row Alpha");
        // containers.list-row-sheet: a Button row with a sheet is a row like any other: leading, not a push button.
        var sheetRow = ctx.TextBlockWith("Row Sheet");
        ctx.Expect(sheetRow is not null && FindAncestor<Button>(sheetRow, _ => true) is { BorderThickness.Left: 0 } rowButton &&
            ctx.BoundsOf(sheetRow).Left - ctx.BoundsOf(rowButton).Left < 20,
            "containers.list-row-sheet: a Button row with a sheet should be a borderless row with a leading label");
        // containers.list-bordered-button: one with a bezel of its own is a push button in the list, level with the text rows.
        var action = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Row Action");
        ctx.Expect(action is { BorderThickness.Left: > 0 } && ctx.BoundsOf(action).Width < 160 &&
            ctx.BoundsOfText("Row Alpha") is { } textRow && Math.Abs(ctx.BoundsOf(action).Left - textRow.Left) <= 1,
            $"containers.list-bordered-button: a .bordered button should keep its size at the rows' leading edge (width {action?.ActualWidth:F0}, border {action?.BorderThickness.Left})");

        await ctx.InvokeButtonAsync("Toggle Inspector");
        ctx.ExpectText("Inspector Panel");

        await ctx.InvokeButtonAsync("Show Cover");
        await Task.Delay(400);
        ctx.Expect(ctx.OpenDialog() is not null && ctx.PopupHasText("Full Screen Cover Body"),
            "containers.fullScreenCover: expected ContentDialog showing Full Screen Cover Body");
        // It has the window's size and follows it; its content is below the title bar, and centered as in a window.
        // Places here count from below the title bar.
        async Task ExpectCoverAsync(string when)
        {
            var size = ctx.Root.XamlRoot.Size;
            var body = ctx.OpenDialog()?.Content as FrameworkElement;
            var area = body is null ? default : ctx.BoundsOf(body);
            ctx.Expect(Math.Abs(area.Width - size.Width) < 1 && Math.Abs(area.Height - size.Height) < 1 && Math.Abs(area.Left) < 1 && Math.Abs(area.Top + TepWinUIWindow.TitleBarHeight) < 1,
                $"containers.fullScreenCover: {when} it should be as large as the window ({area} of {size})");
            var text = ctx.AllIncludingPopups().OfType<TextBlock>().First(t => t.Text == "Full Screen Cover Body");
            var close = ctx.AllIncludingPopups().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == "Close Cover");
            var middle = (ctx.BoundsOf(text).Top + ctx.BoundsOf(close).Bottom) / 2;
            ctx.Expect(Math.Abs(ctx.BoundsOf(text).Left + ctx.BoundsOf(text).Right - size.Width) < 3 && Math.Abs(middle - (size.Height - TepWinUIWindow.TitleBarHeight) / 2) < 3,
                $"containers.fullScreenCover: {when} its content should be in the middle below the title bar (was at {middle:F0} of {size.Height:F0})");
            await ctx.CaptureAsync($"cover-{when}");
        }
        await ExpectCoverAsync("open");
        var whole = ctx.Window.AppWindow.Size;
        ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(whole.Width * 3 / 4, whole.Height * 3 / 4));
        await Task.Delay(600);
        await ExpectCoverAsync("resized");
        ctx.Window.AppWindow.Resize(whole);
        ctx.OpenDialog()?.Hide(); // as Escape does
        await Task.Delay(400);
        ctx.Expect(ctx.OpenDialog() is not null, "containers.fullScreenCover: only the app should close it");
        if (ctx.OpenDialog() is not null) await ctx.InvokePopupButtonAsync("Close Cover");
        await Task.Delay(500);
        ctx.Expect(ctx.OpenDialog() is null, "containers.fullScreenCover: the app should be able to close it");
        await ctx.InvokeButtonAsync("Show Cover");
        await Task.Delay(500);
        string Focused() => Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot) is DependencyObject at ? $"{at.GetType().Name} '{VisualTreeDump.TextOf(at)}'" : "nothing";
        var (opened, focused) = (ctx.OpenDialog() is not null, Focused());
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
        await Task.Delay(500);
        ctx.Expect(ctx.OpenDialog() is null, $"containers.fullScreenCover: Escape should press its .cancelAction button (open before: {opened}, focus on {focused}, then on {Focused()})");
    }

    private sealed class SentMessages : ITepWinUIEventSink
    {
        public List<(ulong Handle, string Message)> Sent { get; } = new();
        public void SendTextChanged(ulong handle, string value) => Sent.Add((handle, value));
        public void SendClick(ulong handle) { }
        public void SendBoolChanged(ulong handle, bool value) { }
        public void SendDoubleChanged(ulong handle, double value) { }
        public void SendSelectionChanged(ulong handle, int index) { }
        public void SendFocusChanged(ulong handle, bool isFocused) { }
    }

    /// <summary>TepNativePageDemoView: a page made in C# (CustomerPage) inside a Swift screen.</summary>
    private static async Task CheckNativePageAsync(HarnessContext ctx)
    {
        CustomerPage? Page() => ctx.Find<CustomerPage>(_ => true);
        if (Page() is not { } page)
        {
            ctx.Expect(false, "native.page: the registered page should show");
            return;
        }
        // native.page.fills: under the row of buttons, to the other three edges (Root is inside the screen's padding).
        var (place, root, next) = (ctx.BoundsOf(page), ctx.Root, ctx.BoundsOf(ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Next customer")!));
        ctx.Expect(Math.Abs(place.Left) < 1 && Math.Abs(place.Right - root.ActualWidth) < 1 &&
            Math.Abs(place.Top - (next.Bottom + 12)) < 1 && Math.Abs(place.Bottom - root.ActualHeight) < 1,
            $"native.page.fills: {place.Left:F0},{place.Top:F0} to {place.Right:F0},{place.Bottom:F0} in {root.ActualWidth:F0}x{root.ActualHeight:F0}, under {next.Bottom:F0}");

        // native.page.update: new data reaches the same page, which keeps what was typed.
        ctx.ExpectText("Ada");
        await ctx.SetTextAsync(page.Note, "Call back", "the note");
        await ctx.InvokeButtonAsync("Next customer");
        await Task.Delay(300);
        ctx.ExpectText("Grace");
        ctx.Expect(ReferenceEquals(Page(), page) && page.Note.Text == "Call back", $"native.page.update: the page should stay, with its note (was '{Page()?.Note.Text}')");

        // native.page.send: a message reaches the Swift view as it is now, for the new customer.
        await ctx.InvokeButtonAsync("Save note");
        await Task.Delay(300);
        ctx.ExpectText("Saved for Grace: Call back");
        await ctx.CaptureAsync("page");

        // native.page.close: told when the view goes; shown again, it is a new page.
        ctx.Expect(page.IsOpen, "native.page.close: the page should be open while it shows");
        await ctx.InvokeButtonAsync("Close page");
        await Task.Delay(400);
        ctx.Expect(Page() is null && !page.IsOpen, $"native.page.close: the page should be told that it is gone (shown {Page() is not null}, open {page.IsOpen})");
        await ctx.InvokeButtonAsync("Open page");
        await Task.Delay(400);
        ctx.Expect(Page() is { IsOpen: true } again && !ReferenceEquals(again, page) && again.Note.Text == "", "native.page.close: opened again, it should be a new page");

        // native.page.own: what is in the app's own panel or control stays as the app has it.
        TepWinUINativeViews.Register("Plan", _ => new Canvas { Children = { new TextBlock { Text = "Kitchen" } } }, (_, _) => { });
        TepWinUINativeViews.Register("Room", _ => new Grid { Children = { new TextBox { Text = "Hall" } } }, (_, _) => { });
        TepWinUINativeViews.Register("Name", _ => new TextBox { Text = "Attic" }, (_, _) => { });
        var ownStore = new TepWinUIStore();
        var own = new TepWinUIWindow("Own", ownStore, new SentMessages());
        ownStore.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
                { "op": "create", "handle": 2, "widget": { "kind": "nativeHost", "nativeViewType": "Plan" } },
                { "op": "create", "handle": 3, "widget": { "kind": "nativeHost", "nativeViewType": "Room" } },
                { "op": "create", "handle": 4, "widget": { "kind": "nativeHost", "nativeViewType": "Name" } },
                { "op": "setChildren", "handle": 2, "children": [] },
                { "op": "setChildren", "handle": 3, "children": [] },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4] },
                { "op": "setRoot", "handle": 1 }] }
            """);
        own.Renderer.TryGetElement(1, out var ownRoot);
        own.Activate();
        await Task.Delay(500);
        var ownTexts = ownRoot is null ? "" : string.Join(", ", VisualTreeDump.Walk(ownRoot).Select(x => x is TextBox box ? box.Text : (x as TextBlock)?.Text).Where(t => t is "Kitchen" or "Hall" or "Attic").Distinct());
        ctx.Expect(ownTexts == "Kitchen, Hall, Attic", $"native.page.own: the app's own controls should keep what is in them (was '{ownTexts}')");
        own.Close();

        // native.page.windows: one registration serves another window, and closing that one closes its page.
        var (store, sent) = (new TepWinUIStore(), new SentMessages());
        var window = new TepWinUIWindow("Second", store, sent);
        store.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "nativeHost", "nativeViewType": "CustomerPage", "nativeViewData": { "name": "Lin" } } },
                { "op": "setRoot", "handle": 1 }] }
            """);
        window.Renderer.TryGetElement(1, out var second);
        window.Activate();
        await Task.Delay(500);
        if (second is CustomerPage other)
        {
            other.Note.Text = "Hello";
            await ctx.InvokeAsync(VisualTreeDump.Walk(other).OfType<Button>().First(b => VisualTreeDump.TextOf(b) == "Save note"), "the second page's button");
            ctx.Expect(sent.Sent.SequenceEqual(new[] { (1UL, "Hello") }), $"native.page.windows: its message should come from its own view ({string.Join(", ", sent.Sent)})");
            window.Close();
            await Task.Delay(300);
            ctx.Expect(!other.IsOpen && Page() is { IsOpen: true }, "native.page.windows: closing a window should close its page only");
        }
        else
        {
            ctx.Expect(false, $"native.page.windows: a second window should show the page too (was {second?.GetType().Name ?? "nothing"})");
            window.Close();
        }
    }

    /// <summary>TepScrollAnchorsDemoView: the roles of .defaultScrollAnchor, and a page that keeps its place under another.</summary>
    private static async Task CheckScrollStopsAsync(HarnessContext ctx)
    {
        ScrollViewer? Around(string label)
        {
            DependencyObject? at = ctx.TextBlockWith(label);
            while (at is not null and not ScrollViewer) at = VisualTreeHelper.GetParent(at);
            return at as ScrollViewer;
        }
        await Task.Delay(400);
        var found = new[] { "Page 0", "View 0", "Center 0", "One 0", "Own 0", "Lazy 0", "Flashed 0", "Quiet 0", "Both ways", "One way", "Followed 0", "Faded 0" }.Select(Around).ToList();
        if (found.Any(f => f is null)) { ctx.Expect(false, "scroll.stops: a scroll view is missing"); return; }
        var (flashed, quiet, free, locked) = (found[6]!, found[7]!, found[8]!, found[9]!);

        // scroll.stops: the content comes to rest at a page or view, onward in the direction it was scrolled.
        // Each list: where it is scrolled to, and where it should stop then. The views show 220 of rows of 50.
        async Task Stops(int index, string name, params (double To, double Stop)[] steps)
        {
            var view = found[index]!;
            foreach (var (to, stop) in steps)
            {
                view.ChangeView(null, to, null, disableAnimation: true);
                await Task.Delay(900);
                ctx.Expect(Math.Abs(view.VerticalOffset - stop) < 1.5, $"scroll.stops: {name}, scrolled to {to}, should stop at {stop}, not {view.VerticalOffset:F0} (view {view.ViewportHeight:F0})");
            }
        }
        await Task.WhenAll(
            Stops(0, "pages", (30, 220), (400, 440), (420, 220)),
            Stops(1, "views", (12, 50), (240, 250), (238, 200)),
            Stops(2, "centered views", (12, 15), (240, 215)),
            Stops(3, "one at a time", (12, 50), (240, 100), (20, 50)),
            Stops(4, "the app's own", (100, 70), (120, 140)),
            Stops(5, "lazy rows", (12, 50), (60020, 60000), (59990, 59950)));
        ctx.ExpectText("Own at 140");
        await ctx.CaptureAsync("stopped");
        // Pages follow the size of the scroll view.
        await ctx.InvokeButtonAsync("Taller");
        await Task.Delay(400);
        await Stops(0, "taller pages", (300, 260), (300, 520));

        // scroll.position: a .scrollPosition scrolls to a point, and tells which view is first as the person scrolls.
        await ctx.InvokeButtonAsync("To 500");
        await Task.Delay(700);
        ctx.Expect(Math.Abs(found[10]!.VerticalOffset - 500) < 1.5, $"scroll.position: the app asked for 500, not {found[10]!.VerticalOffset:F0}");
        found[10]!.ChangeView(null, 750, null, disableAnimation: true);
        await Task.Delay(700);
        ctx.ExpectText("At row 15");
        ctx.ExpectText("Showing 15 to 17"); // in a view 150 high
        // scroll.phases: scrolling starts and ends.
        var phases = ctx.Find<TextBlock>(b => b.Text.StartsWith("Phases"))?.Text ?? "";
        ctx.Expect(phases.EndsWith(" idle") && phases.Split(' ').Length > 2, $"scroll.phases: it should have scrolled and come to rest ('{phases}')");

        // scroll.transition: a row fades as it leaves, and learns that it has left.
        double Shows(string label)
        {
            var opacity = 1.0;
            for (DependencyObject? at = ctx.TextBlockWith(label); at is not null and not ScrollViewer; at = VisualTreeHelper.GetParent(at))
                if (at is UIElement element) opacity *= element.Opacity;
            return opacity;
        }
        ctx.ExpectText("The first shows");
        ctx.Expect(Shows("Faded 1") == 1, $"scroll.transition: a row in view should show fully, not {Shows("Faded 1"):F2}");
        found[11]!.ChangeView(null, 125, null, disableAnimation: true);
        await Task.Delay(700);
        ctx.ExpectText("The first is away");
        ctx.Expect(Math.Abs(Shows("Faded 2") - 0.6) < 0.05 && Shows("Faded 3") == 1, $"scroll.transition: half outside, a row should be at 0.6, not {Shows("Faded 2"):F2}, and the next one at 1, not {Shows("Faded 3"):F2}");

        // scroll.axis-lock: a drag goes both ways unless the app wants it kept to one.
        ctx.Expect(!free.IsHorizontalRailEnabled && !free.IsVerticalRailEnabled, "scroll.axis-lock: a drag should go both ways");
        ctx.Expect(locked.IsHorizontalRailEnabled && locked.IsVerticalRailEnabled, "scroll.axis-lock: with .directional, a drag should keep to one direction");

        // scroll.flash: the bars show for a moment when the app asks. Windows can be set to show them always.
        if (!OperatingSystem.IsWindowsVersionAtLeast(10, 0, 18362) || !new Windows.UI.ViewManagement.UISettings().AutoHideScrollBars) return;
        static double Bar(ScrollViewer view) =>
            VisualTreeDump.Walk(view).OfType<Microsoft.UI.Xaml.Controls.Primitives.ScrollBar>().Where(b => b.Orientation == Orientation.Vertical)
                .SelectMany(VisualTreeDump.Walk).OfType<FrameworkElement>()
                .Where(e => e.Name is "VerticalRoot" or "VerticalPanningRoot" && e.Visibility == Visibility.Visible)
                .Select(e => e.Opacity).DefaultIfEmpty(0).Max();
        await Task.Delay(2500);
        var before = Bar(flashed);
        await ctx.InvokeButtonAsync("Flash");
        await Task.Delay(350);
        var (during, other) = (Bar(flashed), Bar(quiet));
        await ctx.CaptureAsync("flash");
        await Task.Delay(3000);
        ctx.Expect(before == 0 && during == 1 && other == 0 && Bar(flashed) == 0, $"scroll.flash: the bar should show for a moment ({before}, {during}, then {Bar(flashed)}; the other {other})");
    }

    private static async Task CheckScrollAnchorsAsync(HarnessContext ctx)
    {
        ScrollViewer? Around(string label)
        {
            DependencyObject? at = ctx.TextBlockWith(label);
            while (at is not null and not ScrollViewer) at = VisualTreeHelper.GetParent(at);
            return at as ScrollViewer;
        }
        string Offset(ScrollViewer? s) => s is null ? "none" : FormattableString.Invariant($"{s.VerticalOffset:F0} of {s.ScrollableHeight:F0}");
        static bool AtEnd(ScrollViewer? s) => s is { ScrollableHeight: > 100 } && Math.Abs(s.VerticalOffset - s.ScrollableHeight) < 2;

        await Task.Delay(400);
        var (chat, follow, start, middle, side) = (Around("Chat 0"), Around("Follow 0"), Around("Start 0"), Around("Middle 0"), Around("At the end"));
        // scroll.roles: content that fits is at the end, in the middle, or on the trailing side.
        if (chat is null || follow is null || start is null || middle is null || side is null)
        {
            ctx.Expect(false, "scroll.roles: a scroll view is missing");
            return;
        }
        var gap = ctx.BoundsOf(chat).Bottom - ctx.BoundsOfText("Chat 1")!.Value.Bottom;
        ctx.Expect(gap is > -1 and < 6, $"scroll.roles: short content should be at the bottom, not {gap:F0} above it");
        var (box, one, two) = (ctx.BoundsOf(middle), ctx.BoundsOfText("Middle 0")!.Value, ctx.BoundsOfText("Middle 1")!.Value);
        ctx.Expect(Math.Abs((one.Top + two.Bottom) / 2 - (box.Top + box.Bottom) / 2) < 3, $"scroll.roles: short content should be in the middle ({one.Top:F0} to {two.Bottom:F0} in {box.Top:F0} to {box.Bottom:F0})");
        gap = ctx.BoundsOf(side).Right - ctx.BoundsOfText("At the end")!.Value.Right;
        ctx.Expect(gap is > -1 and < 3, $"scroll.roles: narrow content should be on the trailing side, not {gap:F0} from it");
        // Each starts where it says, whatever it does later.
        ctx.Expect(follow.VerticalOffset < 1, $"scroll.roles: an anchor for size changes doesn't move the start ({Offset(follow)})");
        ctx.Expect(AtEnd(start), $"scroll.roles: this one starts at the end ({Offset(start)})");
        await ctx.CaptureAsync("start");

        var was = start.VerticalOffset;
        await ctx.InvokeButtonAsync("Add");
        await Task.Delay(500);
        ctx.Expect(AtEnd(chat), $"scroll.roles: content that outgrows the view should show its end ({Offset(chat)})");
        ctx.Expect(follow.VerticalOffset < 1, $"scroll.roles: away from its anchor, it should stay ({Offset(follow)})");
        ctx.Expect(Math.Abs(start.VerticalOffset - was) < 2, $"scroll.roles: held at the top, the end shouldn't be followed ({was:F0}, now {Offset(start)})");
        follow.ChangeView(null, follow.ScrollableHeight, null, disableAnimation: true);
        await Task.Delay(400);
        await ctx.InvokeButtonAsync("Add");
        await Task.Delay(500);
        ctx.Expect(AtEnd(follow), $"scroll.roles: scrolled to its anchor, it should follow ({Offset(follow)})");

        // scroll.kept: a page keeps its place while another is over it.
        var list = Around("Row 0");
        if (list is null) { ctx.Expect(false, "scroll.kept: the list is missing"); return; }
        list.ChangeView(null, 700, null, disableAnimation: true);
        start.ChangeView(null, 150, null, disableAnimation: true);
        await Task.Delay(500);
        var (listAt, startAt) = (list.VerticalOffset, start.VerticalOffset);
        ctx.Expect(listAt > 600 && startAt is > 148 and < 152, $"scroll.kept: could not scroll ({Offset(list)}, {Offset(start)})");
        var row = Enumerable.Range(0, 300).Select(i => $"Row {i}").First(r => ctx.BoundsOfText(r) is { } b && b.Top >= ctx.BoundsOf(list).Top);
        await ctx.InvokeButtonAsync("Next page");
        await Task.Delay(700);
        ctx.ExpectText("The next page");
        var back = ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Back" && b.Visibility == Visibility.Visible);
        if (back is null) { ctx.Expect(false, "scroll.kept: the page has no Back button"); return; }
        await ctx.InvokeAsync(back, "Back");
        await Task.Delay(700);
        ctx.Expect(Around(row) is { } listNow && Math.Abs(listNow.VerticalOffset - listAt) < 2, $"scroll.kept: the list was at {listAt:F0} ({row}), now {Offset(Around(row))}");
        ctx.Expect(Around("Start 0") is { } startNow && Math.Abs(startNow.VerticalOffset - startAt) < 2, $"scroll.kept: the scroll view was at {startAt:F0}, now {Offset(Around("Start 0"))}");
        await ctx.CaptureAsync("after");
    }

    /// <summary>TepLongListsDemoView: a List scrolls, and long lists build only the rows near the viewport.</summary>
    private static async Task CheckScrollToAsync(HarnessContext ctx)
    {
        // Where a text is in the scroll view around it: its top and bottom, and the view's height.
        (double Top, double Bottom, double Height)? PlaceOf(string label)
        {
            if (ctx.TextBlockWith(label) is not { } text) return null;
            DependencyObject? at = text;
            while (at is not null and not ScrollViewer) at = VisualTreeHelper.GetParent(at);
            if (at is not ScrollViewer scroller) return null;
            var (view, bounds) = (ctx.BoundsOf(scroller), ctx.BoundsOf(text));
            return (bounds.Top - view.Top, bounds.Bottom - view.Top, view.Height);
        }
        void ExpectPlace(string id, string label, Func<(double Top, double Bottom, double Height), bool> right) =>
            ctx.Expect(PlaceOf(label) is { } place && right(place), $"{id}: '{label}' is in the wrong place ({PlaceOf(label)?.ToString() ?? "not built"})");
        static bool Visible((double Top, double Bottom, double Height) p) => p.Top >= -1 && p.Bottom <= p.Height + 1;

        // scroll.appear: the last of two scrolls asked for before the first layout. Enough lines follow for it to reach the top.
        await Task.Delay(300);
        ExpectPlace("scroll.appear", "Line 45", p => Math.Abs(p.Top) < 6);
        // scroll.nested: the first one moves the view that only it is about, and not the one around that, which the second one is about.
        ExpectPlace("scroll.nested", "Nested 30", p => Math.Abs(p.Top) < 6);
        ExpectPlace("scroll.nested", "Outer 8", p => Math.Abs(p.Top) < 6);
        // scroll.lazy: a row not built yet goes to its anchor, and stays as rows around it are built.
        await ctx.InvokeButtonAsync("Row 600 to the top");
        await Task.Delay(500);
        ExpectPlace("scroll.lazy", "Row 600", p => p.Top is > -1 and < 12);
        await ctx.CaptureAsync("lazy");
        // scroll.minimal: a row in view does not move; one above comes in at the top.
        var before = PlaceOf("Row 603")?.Top;
        await ctx.InvokeButtonAsync("Show row 603");
        await Task.Delay(400);
        ctx.Expect(before is double was && Math.Abs((PlaceOf("Row 603")?.Top ?? -999) - was) < 1, $"scroll.minimal: a visible row should not move ({before} to {PlaceOf("Row 603")?.Top})");
        await ctx.InvokeButtonAsync("Show row 300");
        await Task.Delay(500);
        ExpectPlace("scroll.minimal", "Row 300", p => Visible(p) && p.Top < 12);
        // scroll.new-row: a row the same handler added.
        await ctx.InvokeButtonAsync("Add a row");
        await Task.Delay(500);
        ExpectPlace("scroll.new-row", "Row 1,000", p => Visible(p) && p.Height - p.Bottom < 40);
        // scroll.animated and scroll.edge.
        await ctx.InvokeButtonAsync("Center a line");
        await ctx.InvokeButtonAsync("Other end");
        await Task.Delay(1200);
        ExpectPlace("scroll.animated", "Line 40", p => Math.Abs((p.Top + p.Bottom) / 2 - p.Height / 2) < 6);
        ExpectPlace("scroll.edge", "Item 59", p => Visible(p) && p.Height - p.Bottom < 12);
        // scroll.anchor: starts at the bottom, stays there as it grows, and lets go once scrolled away.
        bool AtBottom((double Top, double Bottom, double Height) p) => Visible(p) && p.Height - p.Bottom < 12;
        ExpectPlace("scroll.anchor", "Message 49", AtBottom);
        // scroll.list-anchor: also a long list, which builds only the rows near the view.
        bool AtListBottom((double Top, double Bottom, double Height) p) => Visible(p) && p.Height - p.Bottom < 40;
        ExpectPlace("scroll.list-anchor", "Entry 199", AtListBottom);
        await ctx.InvokeButtonAsync("New message");
        await Task.Delay(500);
        ExpectPlace("scroll.anchor", "Message 50", AtBottom);
        ExpectPlace("scroll.list-anchor", "Entry 203", AtListBottom);
        DependencyObject? chat = ctx.TextBlockWith("Message 50");
        while (chat is not null and not ScrollViewer) chat = VisualTreeHelper.GetParent(chat);
        (chat as ScrollViewer)?.ChangeView(null, 100, null, disableAnimation: true);
        await Task.Delay(500);
        await ctx.InvokeButtonAsync("New message");
        await Task.Delay(500);
        ctx.Expect(chat is ScrollViewer { VerticalOffset: > 98 and < 102 }, $"scroll.anchor: scrolled away, it should stay ({(chat as ScrollViewer)?.VerticalOffset})");
        // scroll.twice: a line asked for right after another, before the view shows that one.
        await ctx.InvokeButtonAsync("End, then line 10");
        await Task.Delay(500);
        ExpectPlace("scroll.twice", "Line 10", p => Math.Abs(p.Top) < 6);
        // scroll.right-to-left: a column in view does not move, one that isn't comes into view.
        (double Left, double Right, double Width)? ColumnOf(string label)
        {
            if (ctx.TextBlockWith(label) is not { } text) return null;
            DependencyObject? at = text;
            while (at is not null and not ScrollViewer) at = VisualTreeHelper.GetParent(at);
            if (at is not ScrollViewer scroller) return null;
            var (view, bounds) = (ctx.BoundsOf(scroller), ctx.BoundsOf(text));
            return (bounds.Left - view.Left, bounds.Right - view.Left, view.Width);
        }
        var first = ColumnOf("Right 1");
        await ctx.InvokeButtonAsync("Show column 1");
        await Task.Delay(400);
        ctx.Expect(first is { } was1 && ColumnOf("Right 1") is { } is1 && Math.Abs(is1.Left - was1.Left) < 1, $"scroll.right-to-left: a visible column should not move ({first} to {ColumnOf("Right 1")})");
        ctx.Expect(ColumnOf("Inner 1") is { } inner1 && inner1.Left >= -1 && inner1.Right <= inner1.Width + 1, $"scroll.right-to-left: 'Inner 1' should be in view ({ColumnOf("Inner 1")})");
        await ctx.InvokeButtonAsync("Show column 20");
        await Task.Delay(400);
        foreach (var name in new[] { "Right 20", "Inner 20" })
        {
            ctx.Expect(ColumnOf(name) is { } c && c.Left >= -1 && c.Right <= c.Width + 1, $"scroll.right-to-left: '{name}' should be in view ({ColumnOf(name)})");
        }
        await ctx.CaptureAsync("after");
    }

    /// <summary>
    /// TepLayoutLabelsDemoView: a custom Layout gives each child its whole natural width, whatever
    /// fraction of a point that is, so no label is cut short (docs/conformance/containers.md).
    /// </summary>
    private static async Task CheckLayoutLabelsAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        var labels = ctx.All().OfType<TextBlock>().Where(t => t.ActualWidth > 0 && t.Text.Length > 0).ToList();
        ctx.Expect(labels.Count >= 20, $"containers.layout-labels: expected 20 labels, found {labels.Count}");
        var cut = labels.Where(t => t.IsTextTrimmed).Select(t => $"'{t.Text}' in {t.ActualWidth:F2}").ToList();
        var phrases = labels.Where(t => t.Text.StartsWith("Item ")).ToList();
        ctx.Expect(phrases.Count == 240, $"containers.layout-labels: expected 240 phrases, found {phrases.Count}");
        var wrapped = phrases.Where(t => t.ActualHeight > t.FontSize * 2).Select(t => $"'{t.Text}'").ToList();
        ctx.Expect(wrapped.Count == 0, $"containers.layout-labels: at its natural width no label wraps, but {wrapped.Count} did: {string.Join(", ", wrapped)}");
        ctx.Expect(cut.Count == 0, $"containers.layout-labels: no label should be cut short, but {string.Join(", ", cut)}");
    }

    /// <summary>
    /// TepLayoutPlaceDemoView: a view that is narrower than what its custom Layout proposes stands where the layout puts
    /// its middle, and stays there (docs/conformance/layout.md).
    /// </summary>
    private static async Task CheckLayoutPlaceAsync(HarnessContext ctx)
    {
        await Task.Delay(400);
        // The boxes are 600 wide and in the middle of the window.
        async Task ExpectPlacesAsync(int changes)
        {
            var left = ctx.Root.ActualWidth / 2 - 300;
            var wanted = new[] { ($"Middle {changes}", 300.0), ($"Third {changes}", 500.0), ($"This note is too long for a third of its box {changes}", 300.0) };
            foreach (var (text, middle) in wanted)
            {
                var places = new List<string>();
                for (var look = 0; look < 10; look++)
                {
                    var place = ctx.BoundsOfText(text) is { } at ? (at.Left + at.Right) / 2 - left : double.NaN;
                    if (!(Math.Abs(place - middle) <= 1.5)) places.Add(place.ToString("F0"));
                    await Task.Delay(30);
                }
                ctx.Expect(places.Count == 0, $"layout.place-anchor: the middle of '{text}' should be at {middle} of its box, but was at {string.Join(", ", places)}");
            }
        }
        await ExpectPlacesAsync(0);
        await ctx.InvokeButtonAsync("Change the notes");
        await ExpectPlacesAsync(1);
        await ctx.CaptureAsync("places");
    }

    /// <summary>
    /// TepLayoutHeightsDemoView: a custom Layout is offered the height it has, not the window's, and gives its views the
    /// heights it places them with. Its views' own heights stay theirs.
    /// </summary>
    private static async Task CheckLayoutHeightsAsync(HarnessContext ctx)
    {
        await Task.Delay(700);
        Windows.Foundation.Rect Text(string text) => ctx.BoundsOfText(text) is { } at ? at : throw new InvalidOperationException($"no text '{text}'");
        Windows.Foundation.Rect Fill(string name)
        {
            var fill = ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == name);
            return fill is null ? throw new InvalidOperationException($"no view '{name}'") : ctx.BoundsOf(fill);
        }
        void ExpectFilled(double height)
        {
            var (above, fill, row) = (Text("Above"), Fill("Fill"), Text("Row"));
            ctx.Expect(Math.Abs(row.Bottom - above.Top - height) < 2, $"layout.heights: the row should end the box of {height}, but is {row.Bottom - above.Top:F0} below its top");
            ctx.Expect(Math.Abs(fill.Top - above.Bottom) < 2 && Math.Abs(fill.Bottom - row.Top) < 2, $"layout.heights: the fill ({fill}) should go from 'Above' ({above}) to the row ({row})");
        }
        ExpectFilled(300);
        var (scrolled, scrolledRow) = (Fill("Scrolled fill"), Text("Scrolled row"));
        ctx.Expect(Math.Abs(scrolled.Height - 40) < 2 && Math.Abs(scrolledRow.Top - scrolled.Bottom) < 2, $"layout.heights: without a limit the layout has its own height ({scrolled}, {scrolledRow})");
        void ExpectColumn(string last, string when)
        {
            var (note, after, below) = (Text(last), Text("After"), Text("Below"));
            ctx.Expect(Math.Abs(after.Top - note.Bottom) < 2 && Math.Abs(below.Top - after.Bottom) < 2, $"layout.heights: {when}, the texts should stand below each other ({note}, {after}, {below})");
        }
        ExpectColumn("First line", "at first");
        void ExpectAtMost(double? height, string when)
        {
            var (over, first, last, under) = (Text("Over"), Text("Line 1"), Text("Line 10"), Text("Under"));
            var texts = over.Height + under.Height;
            var end = height is { } limit ? over.Top + texts + (limit - texts) * 0.75 : last.Bottom + under.Height;
            ctx.Expect(Math.Abs(first.Top - over.Bottom) < 2 && Math.Abs(under.Bottom - end) < 2, $"layout.heights: {when}, 'Under' should end at {end:F0} ({over}, {first}, {last}, {under})");
            DependencyObject? at = ctx.TextBlockWith("Line 1");
            while (at is not null and not ScrollViewer) at = VisualTreeHelper.GetParent(at);
            ctx.Expect(at is ScrollViewer lines && Math.Abs(ctx.BoundsOf(lines).Bottom - under.Top) < 2, $"layout.heights: {when}, the lines should scroll above 'Under' ({(at as ScrollViewer)?.ActualHeight})");
        }
        ExpectAtMost(null, "with room for all lines");
        // The square is as large as the texts around it let it be, and the text under it is always in sight.
        void ExpectSquares(double height, string when)
        {
            foreach (var (number, above) in new[] { ("", 0.0), (" 2", Text("Title").Height) })
            {
                var (name, square, buttons) = (Text("Name" + number), Fill("Square" + number), Text("Buttons" + number));
                var side = Math.Min(130, height - above - name.Height - buttons.Height);
                ctx.Expect(Math.Abs(square.Height - side) < 2.5 && Math.Abs(square.Width - side) < 2.5 && Math.Abs(square.Top - name.Bottom) < 2 && Math.Abs(buttons.Top - square.Bottom) < 2,
                    $"layout.heights: {when}, 'Square{number}' should be {side:F0} wide and high, with a text above and below it ({name}, {square}, {buttons})");
            }
        }
        ExpectSquares(300, "in a high box");
        await ctx.CaptureAsync("high");

        await ctx.InvokeButtonAsync("Change Heights");
        await ctx.InvokeButtonAsync("Grow");
        await Task.Delay(500);
        ExpectFilled(200);
        ExpectAtMost(120, "in a low box");
        ExpectSquares(120, "in a low box");
        var lines = ctx.Find<TextBlock>(t => t.Text.Contains("Last line"));
        ctx.Expect(lines is { ActualHeight: > 60 }, $"layout.heights: a view that grows gets its new height ({lines?.ActualHeight})");
        if (lines is not null) ExpectColumn(lines.Text, "after the first has grown");
        await ctx.CaptureAsync("low");
        await ctx.InvokeButtonAsync("Change Heights");
        await Task.Delay(500);
        ExpectAtMost(null, "in the high box again");
        ExpectSquares(300, "in the high box again");
        ExpectFilled(300);
    }

    /// <summary>
    /// TepFitsButtonsDemoView: a ViewThatFits knows how high a button of each size is here, so it neither squeezes buttons
    /// nor gives up on ones that fit (docs/conformance/layout.md).
    /// </summary>
    private static async Task CheckFitsButtonsAsync(HarnessContext ctx)
    {
        await Task.Delay(700);
        Button? Named(string text) => ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == text);
        foreach (var (size, height) in new[] { ("mini", 24), ("small", 28), ("regular", 32), ("large", 40), ("extraLarge", 48) })
        {
            if (Named($"{size} free") is not { } free) { ctx.Expect(false, $"layout.fits-buttons: no {size} button"); continue; }
            // A line of text is up to 2 points lower at some scales of the screen.
            ctx.Expect(free.ActualHeight <= height && free.ActualHeight > height - 2.5, $"layout.fits-buttons: a {size} button should be about {height} high, not {free.ActualHeight:F2}");
            var inBox = Enumerable.Range(1, 3).Select(n => Named($"{size} {n}")?.ActualHeight ?? 0).ToList();
            ctx.Expect(inBox.All(h => Math.Abs(h - free.ActualHeight) < 0.5), $"layout.fits-buttons: three {size} buttons that fit should be {free.ActualHeight:F2} high, not {string.Join(", ", inBox.Select(h => h.ToString("F2")))}");
            ctx.Expect(ctx.TextBlockWith($"{size} low") is not null, $"layout.fits-buttons: three {size} buttons should give way in a box 2 points too low");
        }
        foreach (var (shown, hidden) in new[] { ("Long in 132", "Short in 132"), ("Short in 124", "Long in 124") })
            ctx.Expect(ctx.TextBlockWith(shown) is not null && ctx.TextBlockWith(hidden) is null, $"layout.fits-padding: '{shown}' should be there and '{hidden}' not");
        if (Named("Late Keep") is { } left && Named("Late Discard") is { } right && ctx.TextBlockWith("Middle") is { } middle)
        {
            var (row, center) = (ctx.BoundsOf(left).Left + ctx.BoundsOf(right).Right, ctx.BoundsOf(middle).Left + ctx.BoundsOf(middle).Right);
            ctx.Expect(Math.Abs(row - center) < 3, $"layout.fits-late-width: columns that learn their width later should stand in the middle, not {(row - center) / 2:F1} beside it");
        }
        else ctx.Expect(false, "layout.fits-late-width: the late buttons are missing");
        // layout.fits-custom-layout: two columns of one width where they fit, and one under the other elsewhere.
        foreach (var (name, width, isBeside) in new[] { ("Wide", 340, true), ("Narrow", 180, false) })
        {
            if (Named($"{name} Keep") is not { } first || Named($"{name} Discard") is not { } second) { ctx.Expect(false, $"layout.fits-custom-layout: the {name} buttons are missing"); continue; }
            var (one, other) = (ctx.BoundsOf(first), ctx.BoundsOf(second));
            var column = isBeside ? (width - 10) / 2 : width;
            ctx.Expect(Math.Abs(one.Width - column) < 1 && Math.Abs(other.Width - column) < 1, $"layout.fits-custom-layout: each {name} button should be {column} wide ({one.Width:F1} and {other.Width:F1})");
            ctx.Expect(isBeside ? Math.Abs(one.Top - other.Top) < 1 && other.Left > one.Right : other.Top > one.Bottom, $"layout.fits-custom-layout: the {name} buttons should be {(isBeside ? "side by side" : "one under the other")} ({one} and {other})");
        }
    }

    /// <summary>
    /// TepTightStackDemoView: a stack that is too low never cuts a line of text or a button; a text of several lines gives
    /// way first, and a row still shortens its texts (docs/conformance/layout.md).
    /// </summary>
    /// <summary>TepLaunchDemoView: a cover that is open from the start, and what is below it.</summary>
    /// <summary>SquaresDemoView at many sizes: no pixel of the red below shows in a green square.</summary>
    private static async Task CheckSquaresAsync(HarnessContext ctx)
    {
        await Task.Delay(400);
        var view = Identified(ctx, "squares")!;
        var (sizes, holes) = (0, new List<string>());
        for (var step = 0; step < 80; step++)
        {
            ctx.Window.AppWindow.Resize(new(500 + step * 3, 400 + step * 2));
            await Task.Delay(60);
            var seen = await HolesAsync();
            // While the window takes its new size, the picture is of two sizes. A hole stays.
            if (seen is { Count: > 0 })
            {
                await Task.Delay(300);
                seen = await HolesAsync();
            }
            if (seen is null) continue;
            sizes++;
            holes.AddRange(seen);
        }
        ctx.Expect(sizes >= 40, $"drawing.canvas: the squares should be looked at in at least 40 sizes ({sizes})");
        ctx.Expect(holes.Count == 0, $"drawing.canvas: what is below shows in {holes.Count} pixels of squares: {string.Join("; ", holes.Take(5))}");

        async Task<List<string>?> HolesAsync()
        {
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(view);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            var (width, height) = (bitmap.PixelWidth, bitmap.PixelHeight);
            if (width < 80 || height < 80 || pixels.Length < width * height * 4) return null;
            var found = new List<string>();
            for (var y = 0; y < height; y++)
            {
                for (var x = 0; x < width; x++)
                {
                    var (column, row) = ((x + 0.5) * 8 / width, (y + 0.5) * 8 / height);
                    // Two pixels at the edges of the squares are mixed.
                    var toEdge = Math.Min(Math.Min(column % 1, 1 - column % 1) * width / 8, Math.Min(row % 1, 1 - row % 1) * height / 8);
                    if (((int)column + (int)row) % 2 != 0 || toEdge < 2) continue;
                    if (pixels[(y * width + x) * 4 + 2] > 40) found.Add($"{x},{y} of {width}x{height}");
                }
            }
            return found;
        }
    }

    private static async Task CheckLaunchAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        // scenes.first-focus: Program checks every window, and this one's focus is in the cover.
        var focused = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        ctx.Expect(focused is Button { FocusState: not FocusState.Keyboard } first && VisualTreeDump.TextOf(first) == "Close cover",
            $"scenes.first-focus: the cover's button should have the focus without a frame ({focused}, {(focused as UIElement)?.FocusState})");
        await ctx.CaptureAsync("cover");
        if (focused is Button close) ((IInvokeProvider)new ButtonAutomationPeer(close)).Invoke();
        await Task.Delay(700);

        // controls.disclosure: room around a label of several lines
        if (ctx.TextBlockWith("First of three lines") is { } top && ctx.TextBlockWith("Last of three lines") is { } bottom && FindAncestor<Expander>(top, _ => true) is { } expander)
        {
            var (header, above, below) = (ctx.BoundsOf(expander), ctx.BoundsOf(top), ctx.BoundsOf(bottom));
            ctx.Expect(above.Top - header.Top >= 7 && header.Bottom - below.Bottom >= 7, $"controls.disclosure: a label of three lines should have room above and below ({header}, {above}, {below})");
        }
        else ctx.Expect(false, "controls.disclosure: the label of three lines should be there");

        // text.baseline
        if (ctx.TextBlockWith("2") is { } raised && FindAncestor<RichTextBlock>(raised, _ => true) is { } formula)
        {
            var above = ctx.BoundsOf(formula).Top + formula.BaselineOffset - ctx.BoundsOf(raised).Top - raised.BaselineOffset;
            ctx.Expect(Math.Abs(above - 6) <= 1.5, $"text.baseline: a raised part should be 6 above the line, not {above:0.#}");
            var spoken = Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(formula);
            ctx.Expect(spoken == "E = mc2 is raised", $"text.baseline: a screen reader is given all of it ('{spoken}')");
        }
        else ctx.Expect(false, "text.baseline: the raised part should be there");
        if (ctx.TextBlockWith("Lifted as a whole") is { } lifted && ctx.TextBlockWith("Played nothing") is { } plain)
            ctx.Expect(Math.Abs(lifted.ActualHeight - plain.ActualHeight - 10) <= 1 && lifted.Padding.Bottom == 10, $"text.baseline: a text that is raised as a whole should have 10 below it ({lifted.ActualHeight:0.#} and {plain.ActualHeight:0.#})");
        else ctx.Expect(false, "text.baseline: the text that is raised as a whole should be there");
        await ctx.CaptureAsync("below");

        // sounds.end: a computer without anything to play it on tells that it couldn't.
        await ctx.InvokeButtonAsync("Play twice");
        for (var i = 0; i < 50 && ctx.HasText("Played nothing"); i++) await Task.Delay(100);
        ctx.Expect(ctx.HasText("Played to its end") || ctx.HasText("Played not at all"), "sounds.end: the app should hear of the end of a sound");
        Console.WriteLine(ctx.HasText("Played to its end") ? "sounds: played to its end" : "sounds: nothing to play it on");
    }

    private static async Task CheckTightStackAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        const string rule = "layout.stack-lines";
        double Height(string text) => ctx.TextBlockWith(text) is { } block ? LayoutInformation.GetLayoutSlot(block).Height : 0;
        Button? ButtonWith(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null and not Button) at = VisualTreeHelper.GetParent(at);
            return at as Button;
        }
        var line = ctx.TextBlockWith("Whole line")?.DesiredSize.Height ?? 0; // its row gives it the height of the button
        var button = ButtonWith("Whole button")?.ActualHeight ?? 0;
        ctx.Expect(line > 10 && button > 34, $"{rule}: there should be a whole line, and a button higher than Windows' smallest, to compare with ({line:0.#}, {button:0.#})");
        foreach (var text in new[] { "First line", "Nested line", "Last line", "Above a spacer", "Between", "Below a spacer", "At the top", "In the middle", "Past the end" })
            ctx.Expect(Height(text) >= line - 0.5, $"{rule}: '{text}' should keep the height of a line ({Height(text):0.#} of {line:0.#})");
        foreach (var text in new[] { "Tight button", "Nested button" })
        {
            var tight = ButtonWith(text);
            // WinUI rounds the same button to 41 or 42 pixels, by where it stands.
            ctx.Expect(tight?.ActualHeight >= button - 1.5, $"{rule}: '{text}' should be as high as a button ({tight?.ActualHeight:0.#} of {button:0.#})");
        }
        var order = new[] { "First line", "Tight button", "Nested button", "Nested line" }.Select(t => ctx.TextBlockWith(t)).OfType<TextBlock>().Select(ctx.BoundsOf).ToList();
        ctx.Expect(order.Count == 4 && order.Zip(order.Skip(1)).All(p => p.First.Bottom <= p.Second.Top + 0.5), $"{rule}: nothing in the low stack should lie over the next ({string.Join(" / ", order)})");
        if (ctx.Find<TextBlock>(t => t.Text.StartsWith("Many lines", StringComparison.Ordinal)) is { } many && ctx.TextBlockWith("Last line") is { } last)
        {
            var (above, below) = (ctx.BoundsOf(many), ctx.BoundsOf(last));
            ctx.Expect(LayoutInformation.GetLayoutSlot(many).Height is var kept && kept >= line - 0.5 && kept + 4 + line <= 70.5, $"{rule}: the text of several lines should give way, to no less than one ({kept:0.#})");
            ctx.Expect(above.Top <= below.Top, $"{rule}: the last line should stay below it ({above}, {below})");
            var lines = LayoutInformation.GetLayoutSlot(many).Height / line;
            ctx.Expect(Math.Abs(lines - Math.Round(lines)) < 0.1, $"{rule}: it should take the height of the lines it shows, not of {lines:0.##}");
        }
        else ctx.Expect(false, $"{rule}: the text of several lines and the last line should be there");
        if (ctx.TextBlockWith("A label too long for its row") is { } label && ctx.TextBlockWith("End") is { } end)
            ctx.Expect(label.ActualWidth < 80 && ctx.BoundsOf(end).Right - ctx.BoundsOf(label).Left <= 100.5, $"{rule}: a row should still shorten its text ({ctx.BoundsOf(label)}, {ctx.BoundsOf(end)})");
        else ctx.Expect(false, $"{rule}: the row should be there");
        // In a row that scrolls each button is as wide as it wants to be, also if it would fill one that doesn't.
        const string scrolled = "A longer button in a scrolled row";
        // A button too wide for its place is cut there, and its own size doesn't tell.
        double Place(string text) => ButtonWith(text) is { } placed ? LayoutInformation.GetLayoutSlot(placed).Width : 0;
        var (own, place, shorter) = (ButtonWith(scrolled)?.ActualWidth ?? 0, Place(scrolled), Place("Short"));
        ctx.Expect(own > 200 && place >= own - 1, $"{rule}: '{scrolled}' should have all of its width in a row that scrolls ({place:0.#} of {own:0.#})");
        ctx.Expect(shorter is > 40 and < 120, $"{rule}: the short button beside it should be no wider than it needs ({shorter:0.#})");
        // A plain menu is only its label.
        var (menu, words) = (ButtonWith("Plain menu")?.ActualWidth ?? 0, ctx.TextBlockWith("Plain menu")?.ActualWidth ?? 0);
        ctx.Expect(words > 30 && Math.Abs(menu - words) < 2, $"{rule}: a plain menu should be as wide as its label ({menu:0.#}, {words:0.#})");
        // The frame's alignment places what is too high for it: past both ends in the middle, past the end at the top.
        void Reaches(string first, string last, double frame, double position)
        {
            DependencyObject? at = ctx.TextBlockWith(first);
            while (at is not null && !(at is TepStackLayoutPanel { Orientation: Orientation.Vertical } && ((FrameworkElement)at).Height == frame)) at = VisualTreeHelper.GetParent(at);
            if (at is not FrameworkElement stack || ctx.TextBlockWith(last) is not { } end)
            {
                ctx.Expect(false, $"{rule}: '{first}' and '{last}' should be in a stack {frame} high");
                return;
            }
            var (box, top, bottom) = (ctx.BoundsOf(stack), ctx.BoundsOf(ctx.TextBlockWith(first)!).Top, ctx.BoundsOf(end).Bottom);
            var (above, below) = (box.Top - top, bottom - box.Top - frame);
            ctx.Expect(above + below > 5 && Math.Abs(above - (above + below) * position) < 1.5, $"{rule}: from '{first}' to '{last}', {position:P0} of what is too much should be above the frame ({above:0.#} above, {below:0.#} below)");
        }
        Reaches("First line", "Nested line", 70, 0.5);
        Reaches("Above a spacer", "Below a spacer", 40, 0.5);
        Reaches("At the top", "Past the end", 40, 0);
        if (ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == "A color of 40") is { } color &&
            ctx.Find<TextBlock>(t => t.Text.StartsWith("Beside a view", StringComparison.Ordinal)) is { } beside)
        {
            var (fixedOne, text) = (ctx.BoundsOf(color), ctx.BoundsOf(beside));
            ctx.Expect(Math.Abs(fixedOne.Height - 40) < 1 && text.Top >= fixedOne.Bottom - 0.5, $"{rule}: a view with a height of its own keeps it ({fixedOne}, then {text})");
        }
        else ctx.Expect(false, $"{rule}: the color and the text below it should be there");
        // What reaches past the frame is there to see and click, not cut off.
        foreach (var text in new[] { "First line", "Nested line", "Above a spacer", "Below a spacer", "Past the end" })
        {
            if (ctx.TextBlockWith(text) is not { } past) continue; // told above
            var center = past.TransformToVisual(null).TransformPoint(new(past.ActualWidth / 2, past.ActualHeight / 2));
            ctx.Expect(VisualTreeHelper.FindElementsInHostCoordinates(center, past.XamlRoot.Content).Contains(past), $"{rule}: '{text}' is past the frame of its stack and should not be cut off");
        }
        await ctx.CaptureAsync("tightstack");
    }

    /// <summary>
    /// TepFitsHeightDemoView: a ViewThatFits chooses by the height it is offered, not by the window's, also when that height
    /// changes (docs/conformance/layout.md).
    /// </summary>
    private static async Task CheckFitsHeightAsync(HarnessContext ctx)
    {
        await Task.Delay(700);
        ctx.Expect(ctx.Root.ActualHeight > 420, $"layout.fits-height: the window has to be higher than the first view ({ctx.Root.ActualHeight})");
        void Shows(string shown, string hidden, string when) =>
            ctx.Expect(ctx.TextBlockWith(shown) is not null && ctx.TextBlockWith(hidden) is null, $"layout.fits-height: {when}, '{shown}' should be there and '{hidden}' not");
        Shows("First low", "First tall", "in a box of 200");
        Shows("Second tall", "Second low", "in a box of 400");
        Shows("Third low", "Third tall", "in a box of 60");
        // The text's own frame, and the host of the whole ViewThatFits with it.
        FrameworkElement? Above(string text, Func<FrameworkElement, bool> isIt)
        {
            for (DependencyObject? at = ctx.TextBlockWith(text); at is not null; at = VisualTreeHelper.GetParent(at))
                if (at is FrameworkElement element && isIt(element)) return element;
            return null;
        }
        var (third, host) = (Above("Third low", e => Math.Abs(e.ActualHeight - 100) < 1), Above("Third low", e => e is TepProposalHost));
        ctx.Expect(third is not null, "layout.fits-height: a view that fits nowhere keeps its height of 100");
        if (third is not null && host is not null)
        {
            var (outer, inner) = (ctx.BoundsOf(host), ctx.BoundsOf(third));
            ctx.Expect(Math.Abs(outer.Top + outer.Bottom - inner.Top - inner.Bottom) < 2, $"layout.fits-height: it reaches past its box evenly ({outer} and {inner})");
            for (DependencyObject? at = third; at is not null && at != VisualTreeHelper.GetParent(host); at = VisualTreeHelper.GetParent(at))
                ctx.Expect(at is not FrameworkElement e || LayoutInformation.GetLayoutSlot(e).Height >= e.DesiredSize.Height - 0.5, $"layout.fits-height: {at.GetType().Name} would be cut off");
        }
        await ctx.CaptureAsync("before");
        await ctx.InvokeButtonAsync("Swap Heights");
        await Task.Delay(700);
        Shows("First tall", "First low", "once its box is 400 high");
        Shows("Second low", "Second tall", "once its box is 200 high");
    }

    [DllImport("user32.dll")]
    private static extern bool PostMessageW(nint window, uint message, nint wParam, nint lParam);

    /// <summary>TepDialogOptionsDemoView: what is in an alert besides text and buttons, and a window that asks before it closes.</summary>
    private static async Task CheckDialogsAsync(HarnessContext ctx)
    {
        // present.alert.options
        await ctx.InvokeButtonAsync("Rename");
        await Task.Delay(500);
        var alert = ctx.OpenDialog();
        ctx.Expect(alert is not null, "alert: a dialog should open");
        if (alert is null) return;
        await ctx.CaptureAsync("alert");
        ctx.Expect(alert.Title is Grid { Children: [FontIcon { Glyph.Length: > 0 }, TextBlock { Text: "Rename the item?" }] }, "alert: a warning sign beside the title");
        ctx.Expect(Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(alert) == "Rename the item?", "alert: named by its title");
        var parts = ctx.AllIncludingPopups().ToList();
        var field = parts.OfType<TextBox>().FirstOrDefault();
        var box = parts.OfType<CheckBox>().FirstOrDefault();
        ctx.Expect(field is { Text: "Old", ActualWidth: > 100 }, "alert: its field is shown with its text");
        ctx.Expect(box is { ActualHeight: > 0 } && ctx.PopupHasText("Never ask again"), "alert: its box to tick is shown");
        if (field is null || box is null) return;
        await ctx.SetTextAsync(field, "New", "the alert's field");
        (FrameworkElementAutomationPeer.CreatePeerForElement(box).GetPattern(PatternInterface.Toggle) as IToggleProvider)?.Toggle();
        await Task.Delay(300);
        ctx.Expect(ctx.OpenDialog() is not null, "alert: it stays open while it is filled in");
        ctx.ExpectText("Name New, suppressed yes, answer none");
        await ctx.InvokePopupButtonAsync("Rename It");
        await Task.Delay(500);
        ctx.ExpectText("Name New, suppressed yes, answer renamed");
        ctx.Expect(ctx.OpenDialog() is null, "alert: its button closes it");
        await ctx.InvokeButtonAsync("Plain Alert");
        await Task.Delay(500);
        ctx.Expect(ctx.OpenDialog()?.Title is Grid { Children: [FrameworkElement { ActualWidth: > 20 } and not FontIcon, TextBlock { Text: "No symbol" }] }, "alert: a picture beside the title");
        await ctx.CaptureAsync("picture");
        await ctx.InvokePopupButtonAsync("Fine");
        await Task.Delay(400);

        // present.close-question, in a window of its own that can go.
        var session = tepui_demo_create_winui_dialogs_session();
        var other = TepWinUIApplication.OpenSessionWindow("Asks first", session);
        var isClosed = false;
        other.Closed += (_, _) => isClosed = true;
        other.Activate();
        await Task.Delay(1500);
        var failures = new List<string>();
        var second = new HarnessContext(other.RootHost, failures, window: other);
        async Task PressCloseAsync()
        {
            const uint WM_SYSCOMMAND = 0x0112;
            const nint SC_CLOSE = 0xF060;
            PostMessageW(WinRT.Interop.WindowNative.GetWindowHandle(other), WM_SYSCOMMAND, SC_CLOSE, 0);
            await Task.Delay(800);
        }
        await PressCloseAsync();
        ctx.Expect(!isClosed, "closing: the window stays while it asks");
        if (isClosed) return;
        ctx.Expect(second.OpenDialog()?.Title as string == "Close without saving?", "closing: the app's question is shown");
        await second.InvokePopupButtonAsync("Stay");
        await Task.Delay(500);
        ctx.Expect(!isClosed && second.OpenDialog() is null && second.HasText("answer stayed"), "closing: the window stays when told to");
        await PressCloseAsync();
        ctx.Expect(!isClosed && second.OpenDialog() is not null, "closing: it asks again the next time");
        await second.InvokePopupButtonAsync("Close Anyway");
        for (var i = 0; i < 30 && !isClosed; i++) await Task.Delay(100);
        ctx.Expect(isClosed, "closing: the window goes when it is let go");
        foreach (var failure in failures) ctx.Expect(false, "closing: " + failure);
        if (!isClosed) other.Close();
    }

    /// <summary>TepWindowsDemoApp: what Windows says of the windows that the app opens.</summary>
    private static async Task CheckWindowsAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        var main = WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window);
        static nint Named(string title) => TepWindows.Mine().FirstOrDefault(w => TepWindows.Title(w) == title);
        async Task<nint> OpenAsync(string button, string title)
        {
            await ctx.InvokeButtonAsync(button);
            for (var i = 0; i < 40 && Named(title) == 0; i++) await Task.Delay(100);
            await Task.Delay(700);
            var window = Named(title);
            ctx.Expect(window != 0, $"scenes.windows: '{button}' should open '{title}'");
            if (TepWinUIApplication.OpenWindows.FirstOrDefault(w => WinRT.Interop.WindowNative.GetWindowHandle(w) == window) is { } opened)
                ctx.Expect(!ShowsFocusFrame(opened), $"scenes.first-focus: '{title}' shouldn't open with the keyboard's focus frame");
            return window;
        }
        async Task PressCloseAsync(nint window)
        {
            PostMessageW(window, 0x0112, 0xF060, 0);
            await Task.Delay(700);
        }
        static bool ShowsFocusFrame(Window window) =>
            Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(window.Content.XamlRoot) is UIElement { FocusState: FocusState.Keyboard, UseSystemFocusVisuals: true };
        var scale = ctx.Root.XamlRoot.RasterizationScale;
        var work = Microsoft.UI.Windowing.DisplayArea.GetFromWindowId(ctx.Window.AppWindow.Id, Microsoft.UI.Windowing.DisplayAreaFallback.Nearest).WorkArea;

        // scenes.first-focus: a key that does nothing here
        var first = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.F24);
        var second = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        ctx.Expect(ShowsFocusFrame(ctx.Window) && first == second,
            $"scenes.first-focus: the frame should show from the first key on, around the control that had the focus ({first} and then {second}, {(second as UIElement)?.FocusState})");

        // scenes.window-limits
        var usual = TepWindows.Style(main);
        ctx.Expect((usual & (TepWindows.Frame | TepWindows.MinimizeBox | TepWindows.MaximizeBox)) == (TepWindows.Frame | TepWindows.MinimizeBox | TepWindows.MaximizeBox),
            "scenes.window-limits: a window has all its buttons and borders otherwise");
        var fixedWindow = await OpenAsync("Open Fixed", "Fixed Window");
        if (fixedWindow == 0) return;
        ctx.Expect((TepWindows.Style(fixedWindow) & (TepWindows.Frame | TepWindows.MinimizeBox | TepWindows.MaximizeBox)) == 0,
            $"scenes.window-limits: it can't be resized or minimized ({TepWindows.Style(fixedWindow):X})");
        var (fixedWidth, fixedHeight) = TepWindows.ClientSize(fixedWindow);
        ctx.Expect(Math.Abs(fixedWidth / scale - 420) <= 3 && Math.Abs(fixedHeight / scale - 340) <= 3,
            $"scenes.window-limits: it has the scene's size below its title bar ({fixedWidth / scale:F0} x {fixedHeight / scale:F0})");
        await PressCloseAsync(fixedWindow);
        ctx.Expect(Named("Fixed Window") != 0, "scenes.window-limits: a person can't close it");
        await ctx.InvokeButtonAsync("Close Fixed");
        await Task.Delay(700);
        ctx.Expect(Named("Fixed Window") == 0, "scenes.window-limits: the app can close it");

        // In front of the main window
        var tools = await OpenAsync("Open Tools", "Tool Window");
        ctx.Expect(TepWindows.Owner(tools) == main, "scenes.window-limits: a utility window stays in front of the main window");
        var toolFrame = TepWindows.Bounds(tools);
        ctx.Expect(Math.Abs(toolFrame.Left - work.X) <= 2 && Math.Abs(toolFrame.Top - work.Y) <= 2,
            $"scenes.window-position: .topLeading should be the work area's corner, {work.X},{work.Y}, not {toolFrame.Left},{toolFrame.Top}");
        await ctx.InvokeButtonAsync("Close Tools");
        await Task.Delay(700);
        ctx.Expect(Named("Tool Window") == 0 && TepWindows.IsVisible(main), "scenes.windows: the main window stays when the tools close");

        // Pushed, with the size of its content
        var small = await OpenAsync("Push Small", "Small Window");
        ctx.Expect(!TepWindows.IsVisible(main), "scenes.windows: a pushed window hides the one it came from");
        ctx.Expect((TepWindows.Style(small) & TepWindows.Frame) == 0, "scenes.window-limits: a window with the size of its content can't be resized");
        var (smallWidth, smallHeight) = TepWindows.ClientSize(small);
        ctx.Expect(smallWidth / scale is > 80 and < 250 && smallHeight / scale is > 90 and < 200, $"scenes.window-limits: it has the size of its content ({smallWidth / scale:F0} x {smallHeight / scale:F0})");
        var smallFrame = TepWindows.Bounds(small);
        ctx.Expect(Math.Abs(smallFrame.Right - work.X - work.Width) <= 2 && Math.Abs(smallFrame.Bottom - work.Y - work.Height) <= 2,
            $"scenes.window-position: .bottomTrailing should be the work area's corner, {work.X + work.Width},{work.Y + work.Height}, not {smallFrame.Right},{smallFrame.Bottom}");
        await Task.Delay(1800);
        ctx.Expect(TepWindows.Bounds(small).Right <= work.X + work.Width + 2, "scenes.on-screen: a window that grows with its content stays on the display");
        var (longWidth, longHeight) = TepWindows.ClientSize(small);
        ctx.Expect(longWidth > smallWidth + 60 * scale && longHeight == smallHeight, $"scenes.window-limits: it grows with its content ({longWidth / scale:F0} x {longHeight / scale:F0})");
        await PressCloseAsync(small);
        ctx.Expect(Named("Small Window") == 0 && TepWindows.IsVisible(main), "scenes.windows: the window comes back when the pushed one closes");

        // A size from its content and the display
        var placed = await OpenAsync("Open Placed", "Placed Window");
        var (placedWidth, placedHeight) = TepWindows.ClientSize(placed);
        ctx.Expect(placedWidth / scale is > 90 and <= 405 && Math.Abs(placedHeight / scale - 40 - work.Height / scale / 2) <= 3,
            $"scenes.windows: the scene says how large it starts ({placedWidth / scale:F0} x {placedHeight / scale:F0}, work area {work.Height / scale:F0})");
        var placedFrame = TepWindows.Bounds(placed);
        ctx.Expect(Math.Abs(placedFrame.Left - work.X - 100 * scale) <= 2 && Math.Abs(placedFrame.Top - work.Y - 50 * scale) <= 2,
            $"scenes.window-position: the scene's point is 100,50 in the work area, not {(placedFrame.Left - work.X) / scale:F0},{(placedFrame.Top - work.Y) / scale:F0}");
        await PressCloseAsync(placed);

        // scenes.window-beside: at a side of another window. A narrow one, so that there is room on any display.
        ctx.Window.AppWindow.MoveAndResize(new Windows.Graphics.RectInt32(work.X + 20, work.Y + 20, work.Width / 2, work.Height - 60));
        await Task.Delay(300);
        var beside = await OpenAsync("Open Beside", "Beside Window");
        var (its, besideFrame) = (ctx.Window.AppWindow, TepWindows.Bounds(beside));
        ctx.Expect(Math.Abs(besideFrame.Left - its.Position.X - its.Size.Width) <= 2 &&
            Math.Abs((besideFrame.Top + besideFrame.Bottom) / 2.0 - its.Position.Y - its.Size.Height / 2.0) <= 2,
            $"scenes.window-beside: it should be in the middle of the trailing side ({besideFrame.Left},{besideFrame.Top}-{besideFrame.Bottom} beside {its.Position.X}+{its.Size.Width},{its.Position.Y}+{its.Size.Height})");
        await PressCloseAsync(beside);

        // What Windows sends as a person resizes: no mouse is used.
        TepWindows.Resize(main, sizing: false);
        await Task.Delay(300);
        ctx.ExpectText("Resizing: none");
        TepWindows.Resize(main, sizing: true);
        await Task.Delay(300);
        ctx.ExpectText("Resizing: none, starts, stops");
    }

    /// <summary>TepFirstWindowDemoApp: the first window closes before the others, and the app goes on.</summary>
    private static async Task CheckFirstWindowAsync(HarnessContext ctx)
    {
        var main = (TepWinUIWindow)ctx.Window;
        static nint Handle(Window window) => WinRT.Interop.WindowNative.GetWindowHandle(window);
        static bool IsShown(Window window) => TepWindows.IsVisible(Handle(window));
        var failures = new List<string>();
        async Task<HarnessContext?> OpenAsync(HarnessContext from, string button)
        {
            var before = TepWinUIApplication.OpenWindows.ToList();
            await from.InvokeButtonAsync(button);
            for (var i = 0; i < 40 && TepWinUIApplication.OpenWindows.Count == before.Count; i++) await Task.Delay(100);
            await Task.Delay(700);
            var opened = TepWinUIApplication.OpenWindows.Except(before).FirstOrDefault();
            ctx.Expect(opened is not null, $"scenes.first-window: '{button}' should open a window");
            return opened is null ? null : new HarnessContext(opened.RootHost, failures, window: opened);
        }
        static async Task PressCloseAsync(Window window)
        {
            PostMessageW(Handle(window), 0x0112, 0xF060, 0);
            await Task.Delay(700);
        }
        // Restoring a window puts it in front, whatever had the keyboard.
        static async Task BringForwardAsync(Window window)
        {
            var presenter = (Microsoft.UI.Windowing.OverlappedPresenter)window.AppWindow.Presenter;
            presenter.Minimize();
            await Task.Delay(500);
            presenter.Restore(true);
            await Task.Delay(700);
        }
        ctx.ExpectText("More windows can open");
        main.SetMinimumSize(500, 400);
        if (await OpenAsync(ctx, "New Page") is not { } second) return;
        ctx.ExpectText("2 shown");

        // scenes.window-title: the page's, before the window's own; and scenes.new-window-place
        var program = main.Title.Split(" - ").Last();
        void ExpectTitle(HarnessContext window, string title, string when) => ctx.Expect(
            window.Window.Title == title, $"scenes.window-title: {when}, the window should be '{title}' ('{window.Window.Title}')");
        ExpectTitle(ctx, $"Page 1 - {program}", "on the first page");
        ExpectTitle(second, "Page 2 - Page", "on the second page");
        await second.InvokeButtonAsync("Details");
        ExpectTitle(second, "Details - Page", "after going on");
        ExpectTitle(ctx, $"Page 1 - {program}", "while the other goes on");
        await second.InvokeButtonAsync("Details");
        ExpectTitle(second, "Page 2 - Page", "back again");
        await second.InvokeButtonAsync("Show Sheet");
        await Task.Delay(500);
        ctx.Expect(second.OpenDialog() is not null, "scenes.window-title: the sheet should open");
        ExpectTitle(second, "Page 2 - Page", "under a sheet");
        await second.InvokePopupButtonAsync("Done");
        await Task.Delay(500);
        var places = TepWinUIApplication.OpenWindows.Select(w => (w.AppWindow.Position.X, w.AppWindow.Position.Y)).ToList();
        ctx.Expect(places.Distinct().Count() == places.Count, $"scenes.new-window-place: a new window shouldn't be exactly over another ({string.Join(", ", places)})");

        // scenes.minimum-size: another window of the scene has the same.
        var scale = second.Root.XamlRoot.RasterizationScale;
        second.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(200, 150));
        await Task.Delay(300);
        var size = second.Window.AppWindow.Size;
        ctx.Expect(size.Width >= 500 * scale - 1 && size.Height >= 400 * scale - 1, $"scenes.minimum-size: another window of the scene should have the first one's ({size.Width}x{size.Height} at {scale})");

        // scenes.several-windows
        await BringForwardAsync(second.Window);
        ctx.ExpectText("Page 1 is not active");
        second.ExpectText("Page 2 is active");
        ctx.Expect(TepWinUIApplication.WindowInFront() == second.Window, "scenes.single-instance: the window that was in front last comes forward");
        TepWinUINativeBridge.DeliverOpenUrl("harness://page");
        await Task.Delay(300);
        ctx.ExpectText("The last link came to page 2");
        await BringForwardAsync(main);
        ctx.ExpectText("Page 1 is active");
        second.ExpectText("Page 2 is not active");
        ctx.Expect(TepWinUIApplication.WindowInFront() == main, "scenes.single-instance: the first window, now that it is in front");
        await ctx.CaptureAsync("both");

        // scenes.first-window: it leaves the screen, its views go, and the app stays.
        var isClosed = false;
        main.Closed += (_, _) => isClosed = true;
        await PressCloseAsync(main);
        ctx.Expect(!IsShown(main) && !isClosed, "scenes.first-window: it leaves the screen, and the app that is in it stays");
        second.ExpectText("1 shown");
        ctx.Expect(TepWinUIApplication.WindowInFront() == second.Window, "scenes.single-instance: one that was closed never comes forward");
        if (await OpenAsync(second, "Open Notes") is not { } notes) return;
        notes.ExpectText("Notes, pages: 1");
        ctx.Expect(TepWinUIApplication.WindowInFront() == notes.Window, "scenes.single-instance: a window that the app opened for a link comes forward");
        await PressCloseAsync(notes.Window);
        ctx.Expect(TepWinUIApplication.WindowInFront() == second.Window, "scenes.single-instance: the one before it is next");
        if (await OpenAsync(second, "New Page") is not { } third) return;
        third.ExpectText("2 shown");
        ctx.Expect(third.Window.AppWindow.Position != second.Window.AppWindow.Position, "scenes.new-window-place: nor should the third");
        await PressCloseAsync(second.Window);
        ctx.Expect(!isClosed && IsShown(third.Window), "scenes.first-window: the app goes on with the third window");

        // It ends with the last one. Without this, this program would too, before it could say so.
        Application.Current.DispatcherShutdownMode = DispatcherShutdownMode.OnExplicitShutdown;
        await PressCloseAsync(third.Window);
        ctx.Expect(isClosed && TepWinUIApplication.OpenWindows.Count == 0, $"scenes.first-window: all windows should be gone ({TepWinUIApplication.OpenWindows.Count} left)");
        foreach (var failure in failures) ctx.Expect(false, failure);
    }

    /// <summary>Starts copies of an app of its own (<see cref="CopyApp"/>), while one runs and while one closes.</summary>
    private static async Task CheckStartAgainAsync(HarnessContext ctx)
    {
        var folder = Directory.CreateTempSubdirectory("tep-copies").FullName;
        var copies = new List<System.Diagnostics.Process>();
        System.Diagnostics.Process Start(string? link = null)
        {
            var copy = System.Diagnostics.Process.Start(Environment.ProcessPath!, new[] { "--copy", $"Copies{Environment.ProcessId}", folder, link }.OfType<string>());
            copies.Add(copy);
            return copy;
        }
        bool Said(System.Diagnostics.Process copy, string what) => File.Exists(Path.Combine(folder, $"{copy.Id}.{what}"));
        async Task<bool> WaitAsync(Func<bool> isSo)
        {
            for (var i = 0; i < 200 && !isSo(); i++) await Task.Delay(100);
            return isSo();
        }
        try
        {
            var first = Start();
            ctx.Expect(await WaitAsync(() => Said(first, "window")), "scenes.single-instance: the first copy should open a window");
            var second = Start("harness://page");
            ctx.Expect(await WaitAsync(() => second.HasExited && Said(first, "link")) && !Said(second, "window"),
                "scenes.single-instance: a second start should give its link to the running copy, and end");

            // scenes.open-file: a file that is opened with the app arrives as a link does.
            var page = Path.Combine(folder, "My page.txt");
            File.WriteAllText(page, "");
            var opener = Start(page);
            ctx.Expect(await WaitAsync(() => opener.HasExited && Said(first, "file")) && !Said(opener, "window"),
                "scenes.open-file: a file opened with the app should reach the running copy");

            // Two more, while the first has closed its window but not ended.
            File.WriteAllText(Path.Combine(folder, $"{first.Id}.close"), "");
            ctx.Expect(await WaitAsync(() => Said(first, "closed")) && !first.HasExited, "scenes.start-while-closing: the first copy should take a while to end");
            var (third, fourth) = (Start("harness://page"), Start(page));
            ctx.Expect(await WaitAsync(() => Said(third, "link") || Said(fourth, "link")), "scenes.start-while-closing: a start while the app closes should open it anew, with what it was started with");
            ctx.Expect(await WaitAsync(() => third.HasExited || fourth.HasExited) && Said(third, "window") != Said(fourth, "window"),
                "scenes.start-while-closing: only one of two starts should open a window");
            ctx.Expect(!Said(third, "early") && !Said(fourth, "early"), "scenes.start-while-closing: the new copy should wait until the old one has ended");

            // app.unhandled-error: what ends the app is on record. In copies of their own.
            foreach (var kind in new[] { "event", "queued", "timer", "async" })
            {
                using var failing = System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo(
                    Environment.ProcessPath!, new[] { "--copy", $"Failing{kind}{Environment.ProcessId}", folder }) { RedirectStandardError = true })!;
                var record = failing.StandardError.ReadToEndAsync();
                await WaitAsync(() => Said(failing, "window"));
                File.WriteAllText(Path.Combine(folder, $"{failing.Id}.throw"), kind);
                var hasEnded = await WaitAsync(() => failing.HasExited);
                if (!hasEnded) failing.Kill();
                ctx.Expect(hasEnded, $"app.unhandled-error: an error should end the app ({kind})");
                ctx.Expect((await record).Split("Thrown for a check").Length == 2 && (await record).Contains(nameof(CopyApp)),
                    $"app.unhandled-error: an error that ends the app should say once what and where ({kind}), not '{await record}'");
            }
        }
        finally
        {
            foreach (var copy in copies)
            {
                File.WriteAllText(Path.Combine(folder, $"{copy.Id}.close"), "");
                if (!copy.WaitForExit(5000)) copy.Kill();
            }
            Directory.Delete(folder, true);
        }
    }

    /// <summary>TepWindowValuesDemoApp: a value whose window is there brings that window forward, the first one too.</summary>
    private static async Task CheckWindowValuesAsync(HarnessContext ctx)
    {
        var main = (TepWinUIWindow)ctx.Window;
        static nint Handle(Window window) => WinRT.Interop.WindowNative.GetWindowHandle(window);
        static bool IsMinimized(Window window) => ((Microsoft.UI.Windowing.OverlappedPresenter)window.AppWindow.Presenter).State == Microsoft.UI.Windowing.OverlappedPresenterState.Minimized;
        var failures = new List<string>();
        ctx.ExpectText("Map 1 is ");
        await ctx.InvokeButtonAsync("Open 2");
        for (var i = 0; i < 40 && TepWinUIApplication.OpenWindows.Count < 2; i++) await Task.Delay(100);
        await Task.Delay(700);
        if (TepWinUIApplication.OpenWindows.FirstOrDefault(window => window != main) is not { } opened)
        {
            ctx.Expect(false, "scenes.window-values: a value without a window should open one");
            return;
        }
        var second = new HarnessContext(opened.RootHost, failures, window: opened);
        second.ExpectText("Map 2 is ");

        async Task ExpectForwardAsync(HarnessContext from, string button, Window window, string what)
        {
            // Restoring the window puts it in front, whatever had the keyboard: only a program in front may bring others there.
            var presenter = (Microsoft.UI.Windowing.OverlappedPresenter)from.Window.AppWindow.Presenter;
            presenter.Minimize();
            await Task.Delay(500);
            presenter.Restore(true);
            await Task.Delay(700);
            ctx.Expect(TepWinUIApplication.WindowInFront() == from.Window, $"scenes.window-values: {what}: the other window should be in front before");
            await from.InvokeButtonAsync(button);
            await Task.Delay(900);
            ctx.Expect(TepWinUIApplication.OpenWindows.Count == 2, $"scenes.window-values: {what}: no other window should open ({TepWinUIApplication.OpenWindows.Count})");
            ctx.Expect(TepWindows.IsVisible(Handle(window)) && !IsMinimized(window) && TepWinUIApplication.WindowInFront() == window,
                $"scenes.window-values: {what}: its window should come forward (shown {TepWindows.IsVisible(Handle(window))}, minimized {IsMinimized(window)})");
        }
        await ExpectForwardAsync(second, "Open 1", main, "the first window");
        ctx.ExpectText("Map 1 is active");
        await ExpectForwardAsync(ctx, "Open 2", opened, "another window");
        second.ExpectText("Map 2 is active");
        ((Microsoft.UI.Windowing.OverlappedPresenter)main.AppWindow.Presenter).Minimize();
        await ExpectForwardAsync(second, "Open 1", main, "the first window, minimized");
        PostMessageW(Handle(main), 0x0112, 0xF060, 0);
        await Task.Delay(700);
        ctx.Expect(!TepWindows.IsVisible(Handle(main)), "scenes.window-values: the first window should close");
        await ExpectForwardAsync(second, "Open 1", main, "the first window, closed");
        ctx.ExpectText("Map 1 is active");
        foreach (var failure in failures) ctx.Expect(false, failure);
    }

    /// <summary>TepAppServicesDemoView: the screen stays on while the app asks for it, and its last window stays when its delegate says so.</summary>
    private static async Task CheckAppServicesAsync(HarnessContext ctx)
    {
        // What this thread has asked Windows for: the call answers with the state before it, which is put back.
        static bool KeepsScreenOn()
        {
            const uint Continuous = 0x80000000, DisplayRequired = 2;
            var state = SetThreadExecutionState(Continuous);
            if (state != 0) SetThreadExecutionState(state | Continuous);
            return (state & DisplayRequired) != 0;
        }
        ctx.Expect(!KeepsScreenOn(), "screen: nothing should keep it on at first");
        await ctx.InvokeButtonAsync("Keep On");
        await Task.Delay(300);
        ctx.Expect(KeepsScreenOn(), "screen: it should stay on while the app asks for it");
        await ctx.InvokeButtonAsync("Release");
        await Task.Delay(300);
        ctx.Expect(!KeepsScreenOn(), "screen: it may turn off again");

        // share.link: the system's share window opens over this one, with what the button has. That window
        // belongs to another program, so a stand-in takes its place.
        var own = WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window);
        if (DataTransferManager.IsSupported())
        {
            var open = TepSharing.Open;
            nint opened = 0;
            TepSharing.Open = window => opened = window;
            await ctx.InvokeButtonAsync("Share");
            await Task.Delay(300);
            ctx.Expect(opened == own, "share.link: a ShareLink opens the share window over its own window");
            var offer = TepSharing.OfferOf(own);
            ctx.Expect(offer is { Title: "Words to share", Text: "Words to share\nhttps://example.com/page" }
                && offer.WebLink == new Uri("https://example.com/page"), $"share.link: it should offer the words and the link, not {offer}");

            // share.item: an item of the app's own is exported when the button is pressed, and shared as a file.
            opened = 0;
            await ctx.InvokeButtonAsync("Share Card");
            for (var i = 0; i < 100 && opened == 0; i++) await Task.Delay(50);
            TepSharing.Open = open;
            offer = TepSharing.OfferOf(own);
            var file = offer?.Files.FirstOrDefault();
            ctx.Expect(opened == own && offer is { Text: "A card", Files.Count: 1 } && Path.GetFileName(file) == "Rose- 1-2.png",
                $"share.item: it should offer the message and the card's file, not {offer?.Text} and '{file}'");
            byte[] png = [0x89, 0x50, 0x4E, 0x47];
            ctx.Expect(file is not null && File.Exists(file) && File.ReadAllBytes(file).AsSpan().StartsWith(png), "share.item: the file should be the picture");
        }

        const uint WM_SYSCOMMAND = 0x0112;
        const nint SC_CLOSE = 0xF060;
        PostMessageW(WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window), WM_SYSCOMMAND, SC_CLOSE, 0);
        await Task.Delay(800);
        ctx.ExpectText("Asked to quit 1 times");
        await ctx.CaptureAsync("asked");
    }

    /// <summary>TepTextPicturesDemoView: images among the words of a text.</summary>
    private static async Task CheckTextPicturesAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("start");
        // text.picture: an image stands on the line of the words, in its own size, and isn't read out.
        static List<Run> PicturedRuns(RichTextBlock block) => block.Blocks.OfType<Paragraph>().SelectMany(p => p.Inlines)
            .SelectMany(i => i is Hyperlink link ? link.Inlines.OfType<Run>() : i is Run run ? new[] { run } : Enumerable.Empty<Run>()).ToList();
        RichTextBlock? PicturedWith(string part) => ctx.Find<RichTextBlock>(t => PicturedRuns(t).Any(r => r.Text.Contains(part)));
        RichTextBlock? Pictured() => PicturedWith(" picture");
        var framed = Pictured();
        var picture = framed is null ? null : VisualTreeDump.Walk(framed).OfType<Image>().FirstOrDefault();
        ctx.Expect(picture is { ActualWidth: 40, ActualHeight: 20 }, $"text.picture: 80 by 40 pixels at scale 2 are 40 by 20 points, not {picture?.ActualWidth} by {picture?.ActualHeight}");
        ctx.Expect(picture?.Source is Microsoft.UI.Xaml.Media.Imaging.BitmapImage { PixelWidth: 80 }, "text.picture: the image should be loaded");
        ctx.Expect(framed is not null && FrameworkElementAutomationPeer.CreatePeerForElement(framed).GetName() == "A  picture", "text.picture: only the words are read out");
        if (framed is not null && picture is not null)
        {
            var bottom = ctx.BoundsOf(picture).Bottom - ctx.BoundsOf(framed).Top;
            var line = framed.BaselineOffset;
            ctx.Expect(Math.Abs(bottom - line) < 1.5, $"text.picture: its lower edge should be on the baseline ({bottom:F1}, baseline {line:F1})");
        }

        // Links and background colors after an image: the color is under its own words.
        if (PicturedWith("highlighted") is { } mark)
        {
            var words = PicturedRuns(mark).First(r => r.Text.Contains("highlighted"));
            var (from, to) = (words.ContentStart.GetCharacterRect(LogicalDirection.Forward).X, words.ContentEnd.GetCharacterRect(LogicalDirection.Backward).X);
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(mark);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            var scale = mark.XamlRoot.RasterizationScale;
            var yellow = Enumerable.Range(0, bitmap.PixelWidth).Where(x => Enumerable.Range(0, bitmap.PixelHeight).Any(y =>
                pixels[(y * bitmap.PixelWidth + x) * 4 + 3] > 200 && pixels[(y * bitmap.PixelWidth + x) * 4 + 2] > 180 &&
                pixels[(y * bitmap.PixelWidth + x) * 4 + 1] > 150 && pixels[(y * bitmap.PixelWidth + x) * 4] < 120)).ToList();
            ctx.Expect(yellow.Count > 0 && Math.Abs(yellow[0] / scale - from) < 3 && Math.Abs(yellow[^1] / scale - to) < 3,
                $"text.picture: the background should be under its words ({from:F0} to {to:F0}), not from {yellow.FirstOrDefault() / scale:F0} to {yellow.LastOrDefault() / scale:F0}");
            var press = FrameworkElementAutomationPeer.CreatePeerForElement(mark).GetChildren()?
                .Select(p => p.GetPattern(PatternInterface.Invoke)).OfType<IInvokeProvider>().FirstOrDefault();
            ctx.Expect(press is not null, "text.picture: assistive technology can reach a link after an image");
            press?.Invoke();
            await ctx.ExpectSoonAsync("Opened https://example.com/pictured", "text.picture: the link should open");
        }
        else ctx.Expect(false, "text.picture: the marked text should be shown");
        DependencyObject? shrunk = PicturedWith("get smaller");
        while (shrunk is not null and not TepShrinkHost) shrunk = VisualTreeHelper.GetParent(shrunk);
        ctx.Expect(shrunk is TepShrinkHost { ShownScale: < 0.95 and >= 0.5 }, $"text.picture: one line should get smaller to fit ({(shrunk as TepShrinkHost)?.ShownScale:F2})");
        ctx.Expect(PicturedWith("Heading")?.FontWeight.Weight >= 600, $"text.picture: a section's header looks like one ({PicturedWith("Heading")?.FontWeight.Weight})");

        // A text can lose its image, and get it back.
        await ctx.InvokeButtonAsync("Switch");
        await Task.Delay(200);
        ctx.Expect(Pictured() is null && ctx.TextBlockWith("No picture") is not null, "text.picture: a text can lose its image");
        await ctx.InvokeButtonAsync("Switch");
        await Task.Delay(200);
        ctx.Expect(Pictured() is not null && ctx.TextBlockWith("No picture") is null, "text.picture: and get it back");
    }

    /// <summary>TepTabSidebarDemoView: titles and views around the tabs of a sidebar, and hiding a tab.</summary>
    private static async Task CheckInspectorAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        var window = ctx.Root.XamlRoot.Size;
        void IsLaidOut(double panel, string when)
        {
            // Compared in the window: the root view can be smaller than it without the panel.
            double? Left(string text) => ctx.TextBlockWith(text) is { } block ? block.TransformToVisual(null).TransformPoint(default).X : null;
            var page = ctx.TextBlockWith("The page");
            if (Left("The page") is not { } left || page is null) { ctx.Expect(false, $"containers.inspector-width: {when}: the page should show"); return; }
            var middle = left + page.ActualWidth / 2;
            var expected = (window.Width - (panel > 0 ? panel + 1 : 0)) / 2;
            ctx.Expect(Math.Abs(middle - expected) < 1.5, $"containers.inspector-width: {when}: the page is in the middle of the rest ({middle:F0} vs {expected:F0})");
            if (panel == 0) ctx.Expect(!ctx.HasText("The panel"), $"containers.inspector-width: {when}: no panel");
            else ctx.Expect(Left("The panel") is { } at && Math.Abs(at - (window.Width - panel)) < 1.5, $"containers.inspector-width: {when}: the panel is {panel} wide, at the end ({Left("The panel"):F0} of {window.Width:F0})");
        }
        IsLaidOut(0, "at first");
        await ctx.InvokeButtonAsync("Panel");
        await Task.Delay(300);
        IsLaidOut(220, "with its panel");
        await ctx.CaptureAsync("panel");
        await ctx.InvokeButtonAsync("Width");
        await Task.Delay(300);
        IsLaidOut(360, "with another width");
        await ctx.InvokeButtonAsync("Panel");
        await Task.Delay(300);
        IsLaidOut(0, "with the panel gone");
    }

    private static async Task CheckSearchButtonAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("folded");
        var search = ctx.Find<AutoSuggestBox>(_ => true);
        var button = ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Search trees");
        if (search is null || button is null) { ctx.Expect(false, $"search.minimized: no field or button ({search is not null}, {button is not null})"); return; }
        void IsFolded(bool folded, string when) => ctx.Expect(IsShown(button) == folded && IsShown(search) != folded,
            $"search.minimized: {when}: {(folded ? "only the button" : "only the field")} should show (button {IsShown(button)}, field {IsShown(search)})");
        IsFolded(true, "before it is used");
        ctx.ExpectText("Query '', selected nothing");
        var top = ctx.BoundsOfText("Query '', selected nothing")?.Top;

        await ctx.InvokeAsync(button, "the search button");
        await Task.Delay(400);
        IsFolded(false, "once pressed");
        await ctx.CaptureAsync("open");
        var opened = ctx.Find<TextBlock>(t => t.Text.StartsWith("Query '', selected", StringComparison.Ordinal)) is { } line ? ctx.BoundsOf(line).Top : (double?)null;
        ctx.Expect(opened is { } now && top is { } then && Math.Abs(now - then) < 1, $"search.minimized: the page should stay where it is ({top} vs {opened}; button {button.ActualHeight}, field {search.ActualHeight})");
        var field = VisualTreeDump.Walk(search).OfType<TextBox>().FirstOrDefault();
        if (field is null) { ctx.Expect(false, "search.minimized: the box has no text field"); return; }
        ctx.Expect(field.FocusState != FocusState.Unfocused, "search.minimized: the field should have the focus, to type at once");

        // Left empty it is a button again; with a text it stays.
        ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Fill")!.Focus(FocusState.Programmatic);
        await Task.Delay(400);
        IsFolded(true, "left empty");
        await ctx.InvokeButtonAsync("Fill");
        await Task.Delay(400);
        IsFolded(false, "with a text from the app");
        ctx.Expect(field.Text == "pear tree", $"search.minimized: the field should show the text (was '{field.Text}')");

        field.Select(5, 4);
        await ctx.ExpectSoonAsync("Query 'pear tree', selected 'tree'", "search.selection: the app should know what is selected");
        await ctx.InvokeButtonAsync("Select");
        await Task.Delay(300);
        ctx.Expect(field.SelectedText == "pear", $"search.selection: the app can select (was '{field.SelectedText}')");
        await ctx.CaptureAsync("selected");
        await ctx.InvokeButtonAsync("Empty");
        await Task.Delay(400);
        IsFolded(true, "emptied by the app");
    }

    private static async Task CheckTitleMenuAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        TextBlock? Title(int renamed) => ctx.Find<TextBlock>(t => t.Text == $"Report {renamed}" && IsShown(t));
        DropDownButton? Menu() => ctx.Find<DropDownButton>(IsShown);
        for (var columns = 1; columns <= 3; columns++)
        {
            var before = columns - 1;
            await ctx.CaptureAsync($"columns{columns}");
            if (Title(before) is not { } title || Menu() is not { } menu)
            {
                ctx.Expect(false, $"nav.title-menu: {columns} columns should show the title and its menu ({Title(before) is not null}, {Menu() is not null})");
                return;
            }
            void IsBeside(string when)
            {
                var (text, button) = (ctx.BoundsOf(title), ctx.BoundsOf(menu));
                ctx.Expect(button.Left >= text.Right && button.Left - text.Right < 12 && button.Top < text.Bottom && text.Top < button.Bottom,
                    $"nav.title-menu: {columns} columns, {when}: the menu is right after the title ({text} vs {button})");
            }
            IsBeside("at the start");
            static bool IsPlain(DropDownButton button) => button.Background is SolidColorBrush { Color.A: 0 };
            ctx.Expect(IsPlain(menu), $"nav.title-menu: {columns} columns: only an arrow, without a button's background");
            var left = ctx.BoundsOf(title).Left;
            if (columns < 3)
            {
                var edge = ctx.Find<NavigationView>(_ => true)?.Content is FrameworkElement detail ? ctx.BoundsOf(detail).Left : 0;
                ctx.Expect(Math.Abs(left - edge - 16) < 2, $"nav.title-menu: {columns} columns: the title should start where a page's padding ends ({left - edge:F0} from the page's edge)");
            }

            await ctx.InvokeButtonAsync("Center");
            await Task.Delay(300);
            IsBeside("in the middle");
            await ctx.CaptureAsync($"centered{columns}");
            if (ctx.BoundsOfText($"Page {columns}, renamed {before}") is { } page)
            {
                // The page's text is in the middle of the page. A toolbar's button beside the title takes some of its room.
                var middle = (ctx.BoundsOf(title).Left + ctx.BoundsOf(menu).Right) / 2;
                ctx.Expect(Math.Abs(middle - (page.Left + page.Right) / 2) < (columns == 3 ? 60 : 4) && ctx.BoundsOf(title).Left > left + 40,
                    $"nav.title-menu: {columns} columns: the title is in the middle ({middle:F0} vs {(page.Left + page.Right) / 2:F0})");
            }
            else ctx.Expect(false, "nav.title-menu: the page should show");
            await ctx.InvokeButtonAsync("Center");
            await Task.Delay(300);
            ctx.Expect(Math.Abs(ctx.BoundsOf(title).Left - left) < 1, $"nav.title-menu: {columns} columns: and back at the start");

            // Without a title the menu is still there, and it goes back to the title.
            await ctx.InvokeButtonAsync("Title");
            await Task.Delay(300);
            ctx.Expect(Title(before) is null && Menu() is { } alone && !IsPlain(alone), $"nav.title-menu: {columns} columns: without a title the menu stays, as a button");
            await ctx.InvokeButtonAsync("Title");
            await Task.Delay(300);
            if (Title(before) is { } again)
            {
                title = again;
                IsBeside("with its title again");
            }
            else ctx.Expect(false, $"nav.title-menu: {columns} columns: the title should be back");

            await ctx.InvokeAsync(menu, "the title's menu");
            await Task.Delay(400);
            await ctx.InvokePopupButtonAsync("Rename");
            await ctx.ExpectSoonAsync($"Page {columns}, renamed {columns}", "nav.title-menu: the menu's button should run");
            ctx.Expect(Title(columns) is not null, "nav.title-menu: and the title follow");
            if (columns == 3) break;
            await ctx.InvokeButtonAsync("More Columns");
            await ctx.ExpectSoonAsync($"Page {columns + 1}, renamed {columns}", "nav.title-menu: the next layout");
            await Task.Delay(300);
        }
    }

    private static async Task CheckTabSidebarAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("start");
        var nav = ctx.Find<NavigationView>(_ => true);
        if (nav is null) { ctx.Expect(false, "tabs.sections: no NavigationView"); return; }
        string Rows() => string.Join(", ", nav.MenuItems.Select(m => m switch
        {
            NavigationViewItemSeparator => "-",
            NavigationViewItemHeader { Content: Grid row } => $"[{((TextBlock)row.Children[0]).Text}+{row.Children.Count - 1}]",
            NavigationViewItem tab => tab.Content as string,
            _ => m.GetType().Name,
        }));
        NavigationViewItem Tab(string title) => nav.MenuItems.OfType<NavigationViewItem>().First(i => i.Content as string == title);
        bool Shows(string text) => ctx.TextBlockWith(text) is { } block && IsShown(block);

        ctx.Expect(nav.PaneDisplayMode == NavigationViewPaneDisplayMode.Left, $"tabs.sections: a wide window should have a sidebar ({nav.ActualWidth:F0} wide, {nav.PaneDisplayMode})");
        ctx.Expect(Rows() == "Home, [Library+1], Songs, Albums, -, About", $"tabs.sections: titles above the tabs, and a line after a section ({Rows()})");
        ctx.Expect(Shows("Pane header") && Shows("Pane footer"), "tabs.sections: views above and below the tabs");
        if (ctx.BoundsOfText("Pane header") is { } above && ctx.BoundsOfText("Pane footer") is { } below && ctx.BoundsOfText("Page home, added 0") is { } page)
        {
            var (first, last) = (ctx.BoundsOf(Tab("Home")), ctx.BoundsOf(Tab("About")));
            ctx.Expect(above.Bottom <= first.Top && below.Top >= last.Bottom, "tabs.sections: they are around the tabs, not over them");
            ctx.Expect(above.Right <= page.Left && below.Right <= page.Left, "tabs.sections: they are in the sidebar");
        }
        else ctx.Expect(false, "tabs.sections: header, footer and page should be shown");
        ctx.Expect(Tab("Songs").InfoBadge is { Value: 4 } && Tab("Home").InfoBadge is null, "tabs.sections: the badge is on its own tab, also while another one shows");
        await ctx.InvokeButtonAsync("Add");
        await ctx.ExpectSoonAsync("Page home, added 1", "tabs.sections: the action of a section should run");
        nav.SelectedItem = Tab("About");
        await ctx.ExpectSoonAsync("Page about", "tabs.sections: a tab after a section should show its own page");
        ctx.Expect(ReferenceEquals(nav.SelectedItem, Tab("About")), "tabs.sections: and stay chosen");

        // Folded, there is room for icons only.
        nav.IsPaneOpen = false;
        await Task.Delay(400);
        ctx.Expect(!Shows("Pane header") && !Shows("Pane footer") && !Shows("Library"), "tabs.sections: a folded sidebar shows only its tabs");
        nav.IsPaneOpen = true;
        await Task.Delay(400);
        ctx.Expect(Shows("Pane header") && Shows("Library"), "tabs.sections: and all again when it opens");

        // A narrow one is a tab bar, which has only the tabs.
        nav.Width = 600;
        await Task.Delay(400);
        ctx.Expect(nav.PaneDisplayMode == NavigationViewPaneDisplayMode.Top && Rows() == "Home, Songs, Albums, About" && !Shows("Pane header"), $"tabs.sections: a tab bar has only the tabs ({nav.PaneDisplayMode}: {Rows()})");
        nav.Width = double.NaN;
        await Task.Delay(400);
        ctx.Expect(Rows() == "Home, [Library+1], Songs, Albums, -, About" && Shows("Pane header"), $"tabs.sections: the sidebar comes back whole ({Rows()})");

        // tabs.editing: people hide a tab.
        await ctx.InvokeButtonAsync("Edit");
        await Task.Delay(800);
        await ctx.CaptureAsync("editing");
        List<FrameworkElement> Boxes() => ctx.AllIncludingPopups().Where(e => e is ToggleSwitch or CheckBox).Cast<FrameworkElement>().Distinct().ToList();
        var boxes = Boxes();
        ctx.Expect(boxes.Count == 2, $"tabs.editing: a box for each tab that can be changed ({boxes.Count})");
        if (boxes.Count != 2) return;
        if (boxes[0] is ToggleSwitch toggle) toggle.IsOn = false; else ((CheckBox)boxes[0]).IsChecked = false;
        await Task.Delay(300);
        ctx.Expect(Boxes().Count == 2, "tabs.editing: what is hidden can be shown again");
        await ctx.InvokePopupButtonAsync("Done");
        await Task.Delay(800);
        ctx.Expect(Rows() == "Home, [Library+1], Albums, -, About" && ReferenceEquals(nav.SelectedItem, Tab("About")), $"tabs.editing: a hidden tab goes, and the chosen one stays ({Rows()})");
    }

    /// <summary>TepStyledTextDemoView: the parts of a text have their own styles, and a link is the view's to open.</summary>
    private static async Task CheckStyledTextAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("before");
        static List<Run> Runs(TextBlock block) => block.Inlines
            .SelectMany(i => i is Hyperlink link ? link.Inlines : (IEnumerable<Inline>)new[] { i }).OfType<Run>().ToList();
        static string Joined(TextBlock block) => string.Concat(Runs(block).Select(r => r.Text));
        TextBlock? Block(string start) => ctx.Find<TextBlock>(t => Joined(t).StartsWith(start) || t.Text.StartsWith(start));

        var mixed = Block("Plain, ");
        ctx.Expect(mixed is not null, "text.runs: the text with parts should be shown");
        if (mixed is null) return;
        Run? Part(string text) => Runs(mixed).FirstOrDefault(r => r.Text == text);
        ctx.Expect(Part("bold")?.FontWeight.Weight == 700 && Part("Plain, ")?.FontWeight.Weight == mixed.FontWeight.Weight, "text.runs: only the bold part is bold");
        ctx.Expect(Part("italic")?.FontStyle == Windows.UI.Text.FontStyle.Italic, "text.runs: the italic part");
        ctx.Expect(Part("large")?.FontSize > mixed.FontSize, "text.runs: a part with its own size");
        ctx.Expect(Part("struck")?.TextDecorations == Windows.UI.Text.TextDecorations.Strikethrough, "text.runs: the struck part");
        ctx.Expect(Part("under")?.TextDecorations == Windows.UI.Text.TextDecorations.Underline, "text.runs: the underlined part");
        ctx.Expect(Part("code")?.FontFamily.Source != mixed.FontFamily.Source, "text.runs: the monospaced part");
        ctx.Expect(mixed.Text == Joined(mixed), $"text.runs: the whole text is read as one ('{mixed.Text}')");
        var spoken = FrameworkElementAutomationPeer.CreatePeerForElement(mixed).GetName();
        ctx.Expect(spoken == Joined(mixed), $"text.runs: a screen reader is given the whole text ('{spoken}')");
        ctx.Expect(mixed.ActualHeight > mixed.FontSize * 2.5, $"text.runs: a text with parts wraps ({mixed.ActualHeight:F0} high)");

        // text.digits: a clock does not move as it counts.
        double WidthOf(string text)
        {
            var block = ctx.TextBlockWith(text)!;
            block.Measure(new Windows.Foundation.Size(double.PositiveInfinity, double.PositiveInfinity));
            return block.DesiredSize.Width;
        }
        ctx.Expect(Math.Abs(WidthOf("11:11") - WidthOf("88:88")) < 0.5, $"text.digits: 11:11 and 88:88 should be equally wide, not {WidthOf("11:11"):F1} and {WidthOf("88:88"):F1}");
        // By the property: in some fonts, such as the one of Windows Server, all digits are of equal width.
        ctx.Expect(Typography.GetNumeralAlignment(ctx.TextBlockWith("11:11 ")!) == FontNumeralAlignment.Normal, "text.digits: only where the text asks for it");

        // text.link: the press goes to the view's openURL, not straight to the browser.
        var linked = Block("Read ");
        var link = linked?.Inlines.OfType<Hyperlink>().FirstOrDefault();
        ctx.Expect(link is { NavigateUri: null }, "text.link: the link is a link the view opens");
        if (linked is null || link is null) return;
        ctx.Expect(Joined(linked) == "Read the guide first.", $"text.link: Markdown's marks aren't shown ('{Joined(linked)}')");
        var peer = FrameworkElementAutomationPeer.CreatePeerForElement(linked).GetChildren()?
            .FirstOrDefault(p => p.GetPattern(PatternInterface.Invoke) is IInvokeProvider);
        ctx.Expect(peer is not null, "text.link: assistive technology can reach the link");
        (peer?.GetPattern(PatternInterface.Invoke) as IInvokeProvider)?.Invoke();
        await Task.Delay(300);
        ctx.Expect(ctx.TextBlockWith("Opened https://example.com/guide") is not null, "text.link: a press should reach openURL");
        ctx.Expect(linked.Inlines.Contains(link), "text.link: the link stays the same one when the view updates");

        // link.open-url: so do a Link of its own and one in a menu.
        var site = ctx.Find<HyperlinkButton>(b => VisualTreeDump.TextOf(b) == "The site");
        ctx.Expect(site is { NavigateUri: null }, "link.open-url: the link is one the view opens");
        if (site is not null) (FrameworkElementAutomationPeer.CreatePeerForElement(site).GetPattern(PatternInterface.Invoke) as IInvokeProvider)?.Invoke();
        await Task.Delay(300);
        ctx.ExpectText("Opened https://example.com/site");
        if (await ctx.ExpandAsync("Links"))
        {
            var shop = ctx.AllIncludingPopups().OfType<MenuFlyoutItem>().FirstOrDefault(i => i.Text == "The shop");
            ctx.Expect(shop is not null, "link.open-url: the menu shows its link");
            if (shop is not null) ((IInvokeProvider)new MenuFlyoutItemAutomationPeer(shop)).Invoke();
            await Task.Delay(400);
            ctx.ExpectText("Opened https://example.com/shop");
        }

        // text.symbol: a symbol is drawn in the line, from an icon font, and isn't read out.
        static string Spoken(TextBlock block) => FrameworkElementAutomationPeer.CreatePeerForElement(block).GetName();
        TextBlock? Ending(string end) => ctx.Find<TextBlock>(t => Joined(t).EndsWith(end) || t.Text.EndsWith(end));
        static bool IsIcon(Run run) => run.FontFamily.Source.Contains("Icons") && run.Text != "\u2022";
        var marked = Ending(" deleted");
        ctx.Expect(marked is not null, "text.symbol: the text with two symbols should be shown");
        if (marked is null) return;
        var parts = Runs(marked);
        ctx.Expect(parts.Count == 4 && IsIcon(parts[0]) && !IsIcon(parts[1]) && IsIcon(parts[2]) && !IsIcon(parts[3]), "text.symbol: symbol, words, symbol, words");
        ctx.Expect((parts[0].Foreground as SolidColorBrush)?.Color != (parts[1].Foreground as SolidColorBrush)?.Color, "text.symbol: a symbol has its own color");
        ctx.Expect(parts[2].FontWeight.Weight == 400, "text.symbol: a bold symbol isn't smeared");
        ctx.Expect(parts[0].FontSize == marked.FontSize, $"text.symbol: a symbol goes with its text's size ({parts[0].FontSize:F1} beside {marked.FontSize:F1})");
        ctx.Expect(Spoken(marked) == "Marked, then  deleted", $"text.symbol: only the words are read out ('{Spoken(marked)}')");
        var large = Ending(" Large")!;
        ctx.Expect(Runs(large)[0].FontSize == large.FontSize && large.FontSize > marked.FontSize * 1.5, "text.symbol: it grows with the font");
        ctx.Expect(ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Add item") is not null, "text.symbol: a button is named by its words");
        ctx.Expect(Spoken(Ending("One symbol")!) == "One symbol", "text.symbol: read out before the switch");

        // The same words, in one style and back.
        ctx.Expect(Runs(Block("Same words")!).Count == 2, "text.runs: two parts at first");
        await ctx.InvokeButtonAsync("Switch");
        await Task.Delay(200);
        var same = Block("Same words")!;
        ctx.Expect(same.Text == "Same words" && Runs(same).All(r => r.FontWeight.Weight == same.FontWeight.Weight), $"text.runs: the style goes when its part does ('{same.Text}')");
        var without = Ending("No symbol");
        ctx.Expect(without is not null && Spoken(without) == "No symbol", "text.symbol: its name goes when it does");
        await ctx.InvokeButtonAsync("Switch");
        await Task.Delay(200);
        same = Block("Same words")!;
        ctx.Expect(Runs(same).Count == 2 && Runs(same)[1].FontWeight.Weight == 700, "text.runs: and comes back with it");
    }

    /// <summary>
    /// TepResizeDemoView: a quick view follows a drag, a slow one waits for it to rest, and both end at
    /// the right size. A view that a drag brings has its size in the drag already.
    /// </summary>
    private static async Task CheckResizeAsync(HarnessContext ctx)
    {
        await Task.Delay(400);
        var root = (FrameworkElement)ctx.Window.Content;
        (int Width, int Count) Reader()
        {
            var words = ctx.Find<TextBlock>(t => t.Text.StartsWith("Reader "))!.Text.Split(' ');
            return (int.Parse(words[1]), int.Parse(words[3]));
        }
        TepAspectRatioBox Box() => ctx.Find<TepAspectRatioBox>(_ => true)!;
        // The width of the view in the box, as laid out and as shown.
        (double Laid, double Shown) Kept()
        {
            var view = (FrameworkElement)Box().Child!;
            return (view.ActualWidth, view.ActualWidth * Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementVisual(view).Scale.X);
        }
        (double Box, double Laid, double Shown) dragged = default;
        string? column = null;
        async Task<int> DragAsync(bool pauses = false)
        {
            var before = Reader().Count;
            var size = ctx.Window.AppWindow.Size;
            // In points: in pixels, the last drags would find the window at its least width on a screen at 100 %.
            var stride = (int)Math.Round(6.5 * root.XamlRoot.RasterizationScale);
            // The hardest moment to go on: a new view is laid out and hidden, and its size not yet sent.
            var wentOn = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
            void GoOn(object? sender, object e)
            {
                var text = ctx.Find<TextBlock>(t => t.Text.StartsWith("Below ") || t.Text.StartsWith("Beside "));
                if (text is not { ActualWidth: > 0 } || IsSeen(text)) return;
                root.LayoutUpdated -= GoOn;
                root.DispatcherQueue.TryEnqueue(Microsoft.UI.Dispatching.DispatcherQueuePriority.High, () =>
                {
                    ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(size.Width - 2 * stride, size.Height));
                    wentOn.SetResult();
                });
            }
            if (pauses) root.LayoutUpdated += GoOn;
            for (var step = 1; step <= 20; step++)
            {
                ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(size.Width - stride * step, size.Height));
                // In a pause the app is sent the size.
                if (pauses && step == 1) await Task.WhenAny(wentOn.Task, Task.Delay(2000));
                else await Task.Delay(16);
            }
            root.LayoutUpdated -= GoOn;
            ctx.Expect(!pauses || wentOn.Task.IsCompleted, "resize.switch: a pause should bring a new view, hidden until its size is sent");
            var during = Reader().Count - before;
            dragged = (Box().ActualWidth, Kept().Laid, Kept().Shown);
            var columnText = ctx.Find<TextBlock>(t => t.Text.StartsWith("Below ") || t.Text.StartsWith("Beside "));
            column = IsSeen(columnText) ? columnText!.Text : $"nothing ({columnText?.Text} is hidden)";
            await Task.Delay(800);
            ctx.Expect(Math.Abs(Kept().Laid - Box().ActualWidth) <= 1 && Math.Abs(Kept().Shown - Box().ActualWidth) <= 1,
                $"resize.ratio: at rest the view should be laid out in its box, {Box().ActualWidth:F0} wide, not {Kept()}");
            var expected = (int)Math.Round(root.ActualWidth);
            ctx.Expect(ctx.Find<TextBlock>(t => t.Text.StartsWith("Window ")) is { } window && Math.Abs(int.Parse(window.Text.Split(' ')[1]) - expected) <= 1,
                $"resize: the app should have the window's last width, {expected}");
            ctx.Expect(Math.Abs(Reader().Width - expected) <= 1, $"resize: the reader should have its last width, {expected}, not {Reader().Width}");
            return during;
        }
        // A drag back and forth in which something always waits for its turn before the sizes.
        async Task<int> DragWithoutPauseAsync()
        {
            var before = Reader().Count;
            var size = ctx.Window.AppWindow.Size;
            var stride = (int)Math.Round(6.5 * root.XamlRoot.RasterizationScale);
            var goesOn = true;
            void Work()
            {
                if (!goesOn) return;
                root.DispatcherQueue.TryEnqueue(Microsoft.UI.Dispatching.DispatcherQueuePriority.Normal, Work);
                Thread.Sleep(1);
            }
            Work();
            for (var step = 1; step <= 80; step++)
            {
                ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(size.Width - stride * (step % 20), size.Height));
                await Task.Delay(16);
                root.UpdateLayout(); // comes with each step of a person's drag; here it would wait with the sizes
            }
            var during = Reader().Count - before;
            goesOn = false;
            await Task.Delay(800);
            return during;
        }
        // resize.first: each layout pass is followed by a frame, so what is visible after one is seen.
        var layouts = new List<string>();
        bool IsSeen(TextBlock? text)
        {
            if (text is not { ActualWidth: > 0 }) return false;
            for (DependencyObject? at = text; at is UIElement element; at = VisualTreeHelper.GetParent(at))
            {
                if (!Microsoft.UI.Xaml.Hosting.ElementCompositionPreview.GetElementVisual(element).IsVisible) return false;
            }
            return true;
        }
        void Note(object? sender, object e)
        {
            var outer = ctx.Find<TextBlock>(t => t.Text is "Wide layout" or "Narrow layout");
            if (!IsSeen(outer)) return;
            var inner = ctx.Find<TextBlock>(t => t.Text.StartsWith("Inner "));
            var seen = $"{outer!.Text}, {(IsSeen(inner) ? inner!.Text : "no inner")}";
            if (layouts.LastOrDefault() != seen) layouts.Add(seen);
        }
        root.LayoutUpdated += Note;
        await ctx.InvokeButtonAsync("Open");
        await Task.Delay(500);
        Note(null, root);
        root.LayoutUpdated -= Note;
        ctx.Expect(layouts.SequenceEqual(new[] { "Narrow layout, Inner 100" }),
            $"resize.first: a reader should first be seen in the layout for its own size and with the readers in it, not {string.Join(", then ", layouts)}");

        // Making the window took the app long, so the first drag waits for a rest whatever is in it.
        await DragAsync();
        var quick = await DragAsync();
        ctx.Expect(quick >= 5, $"resize.quick: a quick view should follow the drag, not change {quick} times");
        var busy = await DragWithoutPauseAsync();
        ctx.Expect(busy >= 3, $"resize.busy: a quick view should also follow a drag that leaves the window no pause, not change {busy} times");
        // resize.share: a view that takes longer than a step should gets sizes now and then in a drag without a rest.
        var wide = ctx.Window.AppWindow.Size;
        await ctx.InvokeButtonAsync("Steady");
        await Task.Delay(300);
        await DragAsync();
        ctx.Window.AppWindow.Resize(wide); // the drags after it need the room
        await Task.Delay(800);
        var time = System.Diagnostics.Stopwatch.StartNew();
        var steady = await DragWithoutPauseAsync();
        var most = (int)((time.ElapsedMilliseconds - 800) * 0.3 / 20); // it takes 20 ms each time
        HarnessApp.Log($"resize.share: {steady} times in {time.ElapsedMilliseconds - 800} ms, at most {most}");
        ctx.Expect(steady >= 10 && steady <= most, $"resize.share: the view should follow the drag 10 to {most} times, not {steady} times");
        await ctx.InvokeButtonAsync("Slow");
        await Task.Delay(300);
        await DragAsync(); // the host finds out how long the view takes
        var slow = await DragAsync();
        // resize.ratio: what the app hasn't drawn again is scaled to the space it has now.
        ctx.Expect(Math.Abs(dragged.Shown - dragged.Box) <= 1 && dragged.Laid >= dragged.Box + 50,
            $"resize.ratio: in a drag the view should be scaled to its box, not (box, laid out, shown) {dragged}");
        ctx.Expect(slow <= 2, $"resize.slow: a slow view should wait for the drag to rest, not hold it up {slow} times");

        // resize.switch: a pause in the drag brings another view, and the rest of the drag is held back.
        await ctx.InvokeButtonAsync("Split");
        await Task.Delay(300);
        slow = await DragAsync(pauses: true);
        ctx.Expect(column == "Below 150", $"resize.switch: in the drag the new view should be seen and know its own size, not show '{column}'");
        ctx.Expect(slow <= 2, $"resize.switch: the drag should still wait for a rest, not be held up {slow} times");

        // resize.new: the drag goes on right after the update that brings another view, before that is laid out.
        await ctx.InvokeButtonAsync("Split");
        await Task.Delay(300);
        var columns = new List<string>();
        void See(object? sender, object e)
        {
            var text = ctx.Find<TextBlock>(t => t.Text.StartsWith("Below "));
            if (IsSeen(text) && columns.LastOrDefault() != text!.Text) columns.Add(text.Text);
        }
        root.LayoutUpdated += See;
        var start = ctx.Window.AppWindow.Size;
        var brought = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var hidden = false;
        string? part = null;
        void Step()
        {
            if (brought.Task.IsCompleted || ctx.Find<TextBlock>(t => t.Text.StartsWith("Below ")) is null) return;
            hidden = ((TepWinUI.Host.TepWinUIWindow)ctx.Window).Renderer.HasUnsizedViews;
            part = ctx.Find<TextBlock>(t => t.Text.StartsWith("Part "))?.Text;
            brought.SetResult();
            ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(start.Width - 20, start.Height));
        }
        ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(start.Width - 10, start.Height));
        // From another thread, so that one is always waiting for its turn when an update ends.
        await Task.WhenAny(brought.Task, Task.Run(async () =>
        {
            for (var i = 0; i < 1000 && !brought.Task.IsCompleted; i++)
            {
                root.DispatcherQueue.TryEnqueue(Microsoft.UI.Dispatching.DispatcherQueuePriority.High, Step);
                await Task.Delay(2);
            }
        }));
        await Task.Delay(800);
        root.LayoutUpdated -= See;
        ctx.Expect(columns.SequenceEqual(new[] { "Below 150" }), $"resize.new: the new view should only be seen at its own size, not as {string.Join(", then ", columns)}");

        ctx.Expect(!hidden && part == "Part 50", $"resize.new: right after the update the views should all have their sizes and be shown, not {(hidden ? "hidden" : "shown")} with '{part}'");

        // resize.goes-on: a step that comes during a long update doesn't wait until the new views have all their sizes.
        var handle = WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window);
        var (letIn, seenThen) = (false, "no step came during an update");
        // The real mouse stays with the person at the computer.
        var isWaiting = 0;
        var renderer = ((TepWinUI.Host.TepWinUIWindow)ctx.Window).Renderer;
        var mouse = renderer.IsStepWaiting;
        renderer.IsStepWaiting = () => Volatile.Read(ref isWaiting) == 1;
        for (var attempt = 0; attempt < 6 && !letIn; attempt++)
        {
            await ctx.InvokeButtonAsync("Split");
            await Task.Delay(400);
            var from = ctx.Window.AppWindow.Size;
            // The update begins once the drag has rested; the second step is from another thread, as a person's is.
            ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(from.Width - 6, from.Height));
            var wait = 150 + 20 * attempt;
            await Task.Run(async () =>
            {
                await Task.Delay(wait);
                Volatile.Write(ref isWaiting, 1);
                SetWindowPos(handle, 0, 0, 0, from.Width - 12, from.Height, 0x0016);
                Volatile.Write(ref isWaiting, 0);
            });
            var below = ctx.Find<TextBlock>(t => t.Text.StartsWith("Below "));
            var then = ctx.Find<TextBlock>(t => t.Text.StartsWith("Part "))?.Text;
            if (below is not null) seenThen = $"{below.Text}, {then}, {(IsSeen(below) ? "shown" : "hidden")}";
            letIn = below is not null && then != "Part 50" && IsSeen(below);
            await Task.Delay(800);
            ctx.Expect(ctx.Find<TextBlock>(t => t.Text == "Part 50") is not null, "resize.goes-on: at rest the view should have its size");
        }
        renderer.IsStepWaiting = mouse;
        ctx.Expect(letIn, $"resize.goes-on: the step should come before the new views' sizes, and show them as they are ({seenThen})");

        // resize.rows: rows that come as the window gets higher have their size in the drag too, most of them.
        var full = ctx.Window.AppWindow.Size;
        ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(full.Width, full.Height - 450));
        await Task.Delay(800);
        await ctx.InvokeButtonAsync("Rows");
        await Task.Delay(800);
        List<string> Rows() => ctx.All().OfType<TextBlock>().Where(t => t.Text.StartsWith("Row ")).Select(t => t.Text).ToList();
        var known = Rows().Count(r => r.EndsWith(" 120"));
        var drag = System.Diagnostics.Stopwatch.StartNew();
        for (var step = 1; step <= 30; step++)
        {
            ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(full.Width, full.Height - 450 + 15 * step));
            await Task.Delay(16);
        }
        var took = drag.ElapsedMilliseconds;
        var rows = Rows();
        var sized = rows.Count(r => r.EndsWith(" 120"));
        var report = $"{known} rows, then {rows.Count} with {sized} sized, in {took} ms";
        ctx.Expect(rows.Count > known && sized >= known + (rows.Count - known) / 2, $"resize.rows: rows that come in a drag should know their sizes in it ({report})");
        await Task.Delay(1200);
        ctx.Expect(Rows().All(r => r.EndsWith(" 120")), $"resize.rows: at rest every row should know its size ({report})");
        HarnessApp.Log($"resize.rows: {report}");
    }

    private static async Task CheckChangesAsync(HarnessContext ctx)
    {
        // modifiers.reset: a view goes back to how it was when its modifiers stop setting a value.
        string Describe()
        {
            var text = ctx.TextBlockWith("Changing text")!;
            var framed = ctx.TextBlockWith("Framed text")!;
            var stack = (FrameworkElement)VisualTreeHelper.GetParent(ctx.TextBlockWith("In a stack")!);
            var box = VisualTreeHelper.GetParent(framed) is Border frame ? ctx.BoundsOf(frame) : ctx.BoundsOf(framed);
            return FormattableString.Invariant($"font {text.FontSize} {text.FontWeight.Weight}, color {(text.Foreground as Microsoft.UI.Xaml.Media.SolidColorBrush)?.Color}, lines {text.MaxLines}, ") +
                FormattableString.Invariant($"frame {box.Width:F0}, stack {stack.ActualWidth:F0}x{stack.ActualHeight:F0}");
        }
        var toggle = ctx.Find<ToggleSwitch>(_ => true)!;
        var search = ctx.Find<AutoSuggestBox>(_ => true)!;
        Microsoft.UI.Xaml.Input.KeyboardAccelerator? Shortcut(string label) =>
            ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == label)?.KeyboardAccelerators.FirstOrDefault();

        var before = Describe();
        await ctx.CaptureAsync("before");
        await ctx.InvokeButtonAsync("Switch");
        await Task.Delay(300);
        var during = Describe();
        await ctx.CaptureAsync("during");
        ctx.Expect(during.Contains("frame 300") && during.Contains("stack 320x60") && during.Contains("lines 1"), $"modifiers.reset: the modifiers should apply ({during})");
        // controls.disabled: also where the control is inside a row or beside a list.
        ctx.Expect(!toggle.IsEnabled, "controls.disabled: a disabled Toggle's switch");
        ctx.Expect(!search.IsEnabled, "controls.disabled: a disabled search field");
        // shortcuts: punctuation, digits and keys with no character.
        var control = Windows.System.VirtualKeyModifiers.Control;
        ctx.Expect(Shortcut("Settings") is { Key: (Windows.System.VirtualKey)188 } comma && comma.Modifiers == control, "shortcuts: Command+comma is Ctrl+comma");
        ctx.Expect(Shortcut("Tab three") is { Key: Windows.System.VirtualKey.Number3 } three && three.Modifiers == control, "shortcuts: Command+3 is Ctrl+3");
        ctx.Expect(Shortcut("Default")?.Key == Windows.System.VirtualKey.Enter, "shortcuts: .defaultAction is Enter");
        ctx.Expect(Shortcut("Back out")?.Key == Windows.System.VirtualKey.Escape, "shortcuts: .cancelAction is Escape");
        ctx.Expect(Shortcut("Erase")?.Key == Windows.System.VirtualKey.Delete, $"commands.delete-shortcut: .delete should be the Delete key, not {Shortcut("Erase")?.Key}");

        await ctx.InvokeButtonAsync("Switch");
        await Task.Delay(300);
        ctx.Expect(Describe() == before, $"modifiers.reset: should look as before ({before}; now {Describe()})");
        ctx.Expect(toggle.IsEnabled && search.IsEnabled, "controls.disabled: enabled again");
        ctx.Expect(Shortcut("Settings") is null, "modifiers.reset: a removed shortcut");

        // controls.editor: wraps, and its lines reach the app as lines.
        var editor = ctx.Find<TextBox>(t => t.AcceptsReturn)!;
        ctx.Expect(editor.TextWrapping == TextWrapping.Wrap, "controls.editor: long lines should wrap");
        editor.Text = "One\rTwo\rThree";
        await Task.Delay(300);
        ctx.ExpectText("Lines: 3");
        ctx.Expect(editor.Text == "One\rTwo\rThree", "controls.editor: the update should not rewrite the text");
        await ctx.CaptureAsync("after");

        // core.rest: a window in which nothing happens isn't woken.
        await Task.Delay(1500);
        var wakes = TepWinUI.Core.TepWinUINativeBridge.WakeCount;
        await Task.Delay(2500);
        wakes = TepWinUI.Core.TepWinUINativeBridge.WakeCount - wakes;
        ctx.Expect(wakes <= 1, $"core.rest: a window at rest should not be woken, not {wakes} times in 2.5 seconds");
    }

    private static async Task CheckLongTitleAsync(HarnessContext ctx)
    {
        // split.long-title: trimmed before the toolbar's items, which stay in the window.
        await ctx.CaptureAsync("initial");
        var title = ctx.Find<TextBlock>(t => t.ActualWidth > 0 && t.Text.StartsWith("A page title", StringComparison.Ordinal));
        if (title is not null && ctx.BoundsOfText("First") is { } first && ctx.BoundsOfText("Second") is { } second)
        {
            var window = ctx.Root.XamlRoot.Size.Width;
            ctx.Expect(title.IsTextTrimmed, "split.long-title: the title should be trimmed");
            ctx.Expect(ctx.BoundsOf(title).Right <= first.Left, $"split.long-title: the title should end before the toolbar ({ctx.BoundsOf(title).Right:F0} vs {first.Left:F0})");
            // layout.frame.fill: text that fills the page sits in the middle of what the toolbar leaves.
            if (ctx.BoundsOfText("Detail") is { } middle)
            {
                var left = ctx.BoundsOf(title).Left - 16;
                ctx.Expect(Math.Abs((middle.Left + middle.Right) / 2 - (left + window) / 2) < 6 && middle.Top > ctx.Root.XamlRoot.Size.Height / 3,
                    $"layout.frame.fill: 'Detail' should be centered ({middle.Left:F0},{middle.Top:F0} in {left:F0}-{window:F0})");
            }
            ctx.Expect(second.Right <= window, $"split.long-title: the toolbar should stay in the window ({second.Right:F0} of {window:F0})");
        }
        else ctx.Expect(false, "split.long-title: the title and both buttons should show");

        // toolbar.page: the page's item is in the same row, before those of every page, and goes with it.
        for (var round = 0; round < 2; round++)
        {
            if (ctx.BoundsOfText("Own") is { } own && ctx.BoundsOfText("First") is { } shared)
                ctx.Expect(Math.Abs(own.Top - shared.Top) < 1 && own.Right < shared.Left, $"toolbar.page: 'Own' should be in the row, before 'First' ({own} vs {shared})");
            else ctx.Expect(false, "toolbar.page: the page's item should show");
            await ctx.InvokeButtonAsync("First");
            await Task.Delay(300);
            ctx.Expect(ctx.HasText("Other page") && !ctx.HasText("Own") && ctx.HasText("First"), "toolbar.page: the page's item should go with its page");
            await ctx.InvokeButtonAsync("First");
            await Task.Delay(300);
        }
    }

    /// <summary>TepPaintDemoView: each drawing is looked at in a few places.</summary>
    private static async Task CheckPaintAsync(HarnessContext ctx)
    {
        await Task.Delay(400);
        async Task Check(string drawing, params (int X, int Y, string Color)[] places)
        {
            var view = ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == drawing);
            if (view is null) { ctx.Expect(false, $"drawing.canvas-paint: no {drawing}"); return; }
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(view);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            foreach (var (x, y, expected) in places)
            {
                var i = ((int)(y * bitmap.PixelHeight / view.ActualHeight) * bitmap.PixelWidth + (int)(x * bitmap.PixelWidth / view.ActualWidth)) * 4;
                var (b, g, r, a) = i + 3 < pixels.Length ? (pixels[i], pixels[i + 1], pixels[i + 2], pixels[i + 3]) : ((byte)0, (byte)0, (byte)0, (byte)0);
                var color = a < 128 ? "none" : r > 170 && g > 150 && b < 120 ? "yellow" : r > 170 && b < 120 ? "red" : b > 170 && r < 120 ? "blue" : g > 120 && r < 120 ? "green" : "mixed";
                ctx.Expect(color == expected, $"drawing.canvas-paint: {drawing} at {x},{y} should be {expected}, not {color} ({r},{g},{b},{a})");
            }
        }
        await Check("linear outline", (10, 50, "red"), (90, 50, "blue"), (50, 10, "mixed"), (50, 50, "none"));
        // Close to where the colors meet, so a picture in the wrong place shows.
        await Check("angular outline", (90, 54, "red"), (90, 46, "yellow"), (46, 90, "blue"), (54, 90, "red"), (10, 46, "green"), (10, 54, "blue"), (50, 30, "none"));
        await Check("angular fill", (75, 54, "red"), (75, 46, "yellow"), (46, 75, "blue"), (25, 46, "green"), (3, 3, "none"));
        await Check("ellipse", (80, 30, "red"), (80, 2, "blue"), (4, 30, "blue"), (118, 30, "mixed"), (80, 16, "mixed"));
        await Check("hole", (10, 10, "red"), (40, 30, "none"), (70, 50, "red"));
        await ctx.CaptureAsync("paint");
    }

    /// <summary>DraftsDemoApp: as the Windows session ends, a document's unsaved changes are kept, and the next window shows them.</summary>
    private static async Task CheckDraftsAsync(HarnessContext ctx)
    {
        var root = Environment.GetEnvironmentVariable("LOCALAPPDATA")!;
        string[] Drafts() => Directory.GetDirectories(root, "*.drafts").SelectMany(Directory.GetDirectories).ToArray();
        void AskToEnd() => NativeInput.SendMessageW(WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window), 0x0011, 0, 0); // WM_QUERYENDSESSION
        AskToEnd();
        ctx.Expect(Drafts().Length == 0, "scenes.document-drafts: nothing should be kept of a document without changes");

        if (ctx.All().OfType<TextBox>().FirstOrDefault() is not { } note) { ctx.Expect(false, "scenes.document-drafts: no text field"); return; }
        note.Text = "Not saved yet";
        await Task.Delay(500);
        AskToEnd();
        var kept = Drafts();
        ctx.Expect(kept.Length == 1 && Directory.GetFiles(kept[0]).Any(f => File.ReadAllText(f) == "Not saved yet"),
            $"scenes.document-drafts: the changes should be kept as the session ends ({kept.Length} drafts)");
        if (kept.Length != 1) return;

        // New documents have a window of their own.
        var before = TepWinUIApplication.OpenWindows.ToList();
        var create = ctx.All().OfType<MenuBar>().SelectMany(b => b.Items).SelectMany(i => i.Items).OfType<MenuFlyoutItem>().FirstOrDefault(i => i.Text == "New");
        ctx.Expect(create is not null, "scenes.document-windows: the File menu should have New");
        if (create is not null) (new MenuFlyoutItemAutomationPeer(create).GetPattern(PatternInterface.Invoke) as IInvokeProvider)?.Invoke();
        await Task.Delay(1000);
        var added = TepWinUIApplication.OpenWindows.Except(before).ToList();
        ctx.Expect(added.Count == 1 && VisualTreeDump.Walk(added[0].Content).OfType<TextBox>().Any(b => b.Text == "") && note.Text == "Not saved yet",
            $"scenes.document-windows: New should open another window ({added.Count})");
        foreach (var window in added) window.Close();

        // As left by an earlier run: this window's own draft stays its own.
        var left = Directory.CreateDirectory(Path.Combine(Path.GetDirectoryName(kept[0])!, "left")).FullName;
        foreach (var file in Directory.GetFiles(kept[0]))
        {
            var isAbout = Path.GetFileName(file) == "about.json";
            File.WriteAllText(Path.Combine(left, Path.GetFileName(file)), isAbout ? File.ReadAllText(file) : "From last time");
        }
        var next = TepWinUIApplication.OpenSessionWindow("Next", tepui_demo_create_winui_drafts_session());
        await Task.Delay(1000);
        var shown = VisualTreeDump.Walk(next.Content).OfType<TextBox>().Select(b => b.Text).ToList();
        ctx.Expect(shown.Contains("From last time"), $"scenes.document-drafts: the next window should show the kept changes, not '{string.Join("', '", shown)}'");

        // Such a document is still unsaved, so that closing its window asks.
        var isClosed = false;
        next.Closed += (_, _) => isClosed = true;
        next.Activate();
        await Task.Delay(500);
        PostMessageW(WinRT.Interop.WindowNative.GetWindowHandle(next), 0x0112, 0xF060, 0); // WM_SYSCOMMAND, SC_CLOSE
        await Task.Delay(1000);
        ContentDialog? Asked() => VisualTreeHelper.GetOpenPopupsForXamlRoot(next.Content.XamlRoot).SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<ContentDialog>().FirstOrDefault();
        ctx.Expect(!isClosed && Asked() is not null, "scenes.document-drafts: closing the window should ask about the changes");
        if (isClosed) return;
        next.Close();
        await Task.Delay(300);
        ctx.Expect(Directory.Exists(left), "scenes.document-drafts: a window that is closed without an answer should leave the kept changes");
    }

    /// <summary>TableMenuDemoView, with the mouse: the menu and the primary action of a table's rows, on a cell's text and beside it.</summary>
    private static async Task CheckTableMenuAsync(HarnessContext ctx)
    {
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "table.menu: the harness window is not in the foreground, so the mouse was not used"); return; }
        async Task GoToAsync(string cell, double beside)
        {
            var text = ctx.BoundsOfText(cell)!.Value;
            await mouse.MoveAsync(new(beside > 0 ? text.Right + beside : text.Left + 5, text.Top + text.Height / 2));
        }
        foreach (var (cell, beside, menu) in new[] { ("Tool 3", 0.0, "Clean 3"), ("Tool 3", 80.0, "Clean 3"), ("Use 4", 80.0, "Clean 4"), ("Tool 2", 0.0, "Clean 1 2") })
        {
            await GoToAsync(cell, beside);
            await mouse.RightAsync(down: true);
            await mouse.RightAsync(down: false);
            await Task.Delay(400);
            ctx.Expect(ctx.PopupHasText(menu), $"table.menu: a right click {(beside > 0 ? "beside" : "on")} '{cell}' should open the menu with '{menu}'");
            if (cell == "Tool 2") await ctx.InvokePopupButtonAsync(menu);
            else await ctx.LightDismissAsync();
            await Task.Delay(300);
        }
        await ctx.ExpectSoonAsync("Did: cleaned 2", "table.menu: its item should act on the selected rows");
        foreach (var (cell, beside, row) in new[] { ("Tool 3", 0.0, 3), ("Use 4", 80.0, 4) })
        {
            await GoToAsync(cell, beside);
            await mouse.DoubleClickAsync();
            await ctx.ExpectSoonAsync($"Did: opened {row}", $"table.primary-action: a double click {(beside > 0 ? "beside" : "on")} '{cell}' should run it");
            await Task.Delay(600);
        }
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Up);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Enter);
        await ctx.ExpectSoonAsync("Did: opened 3", "table.primary-action: Enter on the selected row should run it");
    }

    /// <summary>ChartsDemoView: views as the points of a line, a gradient in bars, and the texts of the axes and annotations.</summary>
    private static async Task CheckChartsAsync(HarnessContext ctx)
    {
        await Task.Delay(800);
        await ctx.CaptureAsync("charts");
        var page = (FrameworkElement)ctx.Window.Content;
        var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
        await bitmap.RenderAsync(page);
        var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
        // How many points of a chart have about this color.
        double Colored(string id, Func<byte, byte, byte, bool> isIt)
        {
            if (Identified(ctx, id) is not { } chart) return -1;
            var scale = page.XamlRoot.RasterizationScale;
            var place = chart.TransformToVisual(page).TransformBounds(new Windows.Foundation.Rect(0, 0, chart.ActualWidth, chart.ActualHeight));
            var count = 0;
            for (var y = (int)(place.Y * scale); y < Math.Min((int)(place.Bottom * scale), bitmap.PixelHeight); y++)
                for (var x = (int)(place.X * scale); x < Math.Min((int)(place.Right * scale), bitmap.PixelWidth); x++)
                {
                    var i = (y * bitmap.PixelWidth + x) * 4;
                    if (isIt(pixels[i + 2], pixels[i + 1], pixels[i])) count++;
                }
            return count / scale / scale;
        }
        // Six circles 12 wide.
        var points = Colored("line", (r, g, b) => r > 200 && g is > 100 and < 180 && b < 80);
        ctx.Expect(points is > 500 and < 760, $"charts.symbols: six orange views should be the points ({points:0} of about 680)");
        var texts = ctx.All().OfType<TextBlock>().Select(t => t.Text).ToList();
        foreach (var text in new[] { "Month", "Sold", "Day", "Jan", "North", "Limit", "40", "Feb South" })
            ctx.Expect(texts.Contains(text), $"charts.texts: '{text}' should show");
    }

    /// <summary>FirstCanvasDemoView: the views that a canvas draws show on the first page too. Only looks, as a change would have them drawn again.</summary>
    private static async Task CheckFirstCanvasAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        if (Identified(ctx, "canvas") is not { } canvas) { ctx.Expect(false, "drawing.first-page: no canvas"); return; }
        var page = (FrameworkElement)ctx.Window.Content;
        var scale = page.XamlRoot.RasterizationScale;
        var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
        await bitmap.RenderAsync(page);
        var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
        string At(double x, double y)
        {
            var at = canvas.TransformToVisual(page).TransformPoint(new Windows.Foundation.Point(x, y));
            var i = ((int)(at.Y * scale) * bitmap.PixelWidth + (int)(at.X * scale)) * 4;
            return $"{pixels[i + 2]} {pixels[i + 1]} {pixels[i]}";
        }
        ctx.Expect(At(30, 30) == "255 0 0", $"drawing.first-page: the first view should be red, not {At(30, 30)}");
        ctx.Expect(At(90, 30) == "0 0 255", $"drawing.first-page: the second view should be blue, not {At(90, 30)}");
        ctx.Expect(At(60, 30) == At(60, 5), $"drawing.first-page: nothing is between them ({At(60, 30)}, {At(60, 5)})");
    }

    /// <summary>ColumnWidthsDemoView: a containerRelativeFrame goes by the column of a split view, or the navigation stack, that it is in.</summary>
    private static async Task CheckColumnWidthsAsync(HarnessContext ctx)
    {
        await Task.Delay(600);
        double Width(string id) => Identified(ctx, id)?.ActualWidth ?? -1;
        async Task ExpectHalvesAsync(string when)
        {
            foreach (var column in new[] { "sidebar", "middle", "detail", "stack" })
            {
                var (half, whole) = (Width(column + "-half"), Width(column + "-whole"));
                ctx.Expect(whole > 100 && whole < ctx.Root.ActualWidth * 0.8 && Math.Abs(half - whole / 2) <= 1.5,
                    $"layout.column-widths: {when}, half of the {column} should be {whole / 2:0.0}, not {half:0.0}");
            }
            await ctx.CaptureAsync(when.Replace(' ', '-'));
        }
        await ExpectHalvesAsync("at first");
        var size = ctx.Window.AppWindow.Size;
        ctx.Window.AppWindow.Resize(new Windows.Graphics.SizeInt32(size.Width - (int)(60 * ctx.Root.XamlRoot.RasterizationScale), size.Height));
        await Task.Delay(700);
        await ExpectHalvesAsync("in a narrower window");
    }

    /// <summary>TepWindowTabsDemoView, with real drags: a tab let go away from the strip is the app's to open elsewhere.</summary>
    private static async Task CheckTabTearOffAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        using var taken = ctx.TakeMouse();
        if (taken is not { } mouse)
        {
            ctx.Expect(false, "the window has to be in front for the mouse");
            return;
        }
        DependencyObject top = ctx.Root;
        while (VisualTreeHelper.GetParent(top) is { } parent) top = parent;
        var strip = VisualTreeDump.Walk(top).OfType<TabView>().First();
        string Titles() => string.Join(" ", strip.TabItems.OfType<TabViewItem>().Select(i => i.Header));
        async Task DragAsync(string title, double right, double down, bool isCancelled = false)
        {
            var tab = strip.TabItems.OfType<TabViewItem>().First(i => (string)i.Header == title);
            var place = ctx.BoundsOf(tab);
            var from = new Windows.Foundation.Point(place.X + 30, place.Y + place.Height / 2);
            await mouse.MoveAsync(from);
            await mouse.LeftAsync(down: true);
            for (var step = 1; step <= 12; step++)
            {
                await mouse.MoveAsync(new Windows.Foundation.Point(from.X + right * step / 12, from.Y + down * step / 12));
                await Task.Delay(30);
            }
            await Task.Delay(200);
            if (isCancelled) await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape, repeats: 4); // as long as a person holds it
            await Task.Delay(200);
            await mouse.LeftAsync(down: false);
            await Task.Delay(700);
        }
        async Task ExpectAsync(string what, string tornOff, string titles)
        {
            await ctx.ExpectSoonAsync($"Tore off {tornOff}", $"scenes.tear-off: {what}");
            ctx.Expect(Titles() == titles, $"scenes.tear-off: {what}: the tabs should be {titles}, not {Titles()}");
        }
        await DragAsync("Beta", 40, 250, isCancelled: true);
        await ExpectAsync("Escape should leave the tab where it was", "nothing", "Alpha Beta Gamma Locked");
        await DragAsync("Beta", 40, 250);
        await ExpectAsync("a tab dropped on the page", "Beta", "Alpha Gamma Locked");
        await DragAsync("Alpha", 40, 250);
        await ExpectAsync("a tab that the app keeps should stay", "Alpha", "Alpha Gamma Locked");
        await DragAsync("Gamma", -ctx.BoundsOf(strip.TabItems.OfType<TabViewItem>().First(i => (string)i.Header == "Gamma")).Width - 20, 0);
        await ExpectAsync("a tab moved within the strip isn't torn off", "Alpha", "Gamma Alpha Locked");
        await ctx.CaptureAsync("after");
    }

    /// <summary>TepWindowTabsDemoView: a TabView in the title bar, whose tabs the app has.</summary>
    private static async Task CheckWindowTabsAsync(HarnessContext ctx)
    {
        DependencyObject top = ctx.Root;
        while (VisualTreeHelper.GetParent(top) is { } parent) top = parent;
        TabView? Strip() => VisualTreeDump.Walk(top).OfType<TabView>().FirstOrDefault();
        if (Strip() is not { } strip) { ctx.Expect(false, "scenes.window-tabs: the window has no TabView"); return; }
        string Titles() => string.Join(" ", strip.TabItems.OfType<TabViewItem>().Select(i => i.Header));
        string? Chosen() => (strip.SelectedItem as TabViewItem)?.Header as string;
        void Is(string what, string? actual, string expected) => ctx.Expect(actual == expected, $"scenes.window-tabs: {what} should be {expected}, not {actual}");
        void Shows(string text) => ctx.Expect(ctx.TextBlockWith(text) is not null, $"scenes.window-tabs: the content should say {text}");
        TabViewItem Tab(string title) => strip.TabItems.OfType<TabViewItem>().First(i => (string)i.Header == title);

        var window = strip.XamlRoot.Size;
        var place = strip.TransformToVisual(null).TransformBounds(new Windows.Foundation.Rect(0, 0, strip.ActualWidth, strip.ActualHeight));
        ctx.Expect(place.Top == 0 && place.Height == 40 && Math.Abs(place.Width + place.Left - window.Width) < 2, $"scenes.window-tabs: the strip should fill the title bar, not {place}");
        Is("the tabs", Titles(), "Alpha Beta Gamma Locked");
        Is("the chosen tab", Chosen(), "Alpha");
        ctx.Expect(!Tab("Alpha").IsClosable && Tab("Beta").IsClosable, "scenes.window-tabs: only Alpha can't be closed");
        await ctx.CaptureAsync("windowtabs");

        strip.SelectedItem = Tab("Beta");
        await Task.Delay(300);
        Shows("Shows Beta");

        // The app may refuse, and then the strip must not name something that isn't shown.
        strip.SelectedItem = Tab("Locked");
        await Task.Delay(2600);
        Is("the tab after a refusal", Chosen(), "Beta");

        // As a drag does it: out of the strip and in again.
        var beta = Tab("Beta");
        strip.TabItems.Remove(beta);
        strip.TabItems.Insert(0, beta);
        strip.SelectedItem = beta;
        await Task.Delay(400);
        Shows("Order Beta Alpha Gamma");
        Is("the order", Titles(), "Beta Alpha Gamma Locked");
        Is("the dragged tab", Chosen(), "Beta");
        ctx.Expect(ReferenceEquals(beta, Tab("Beta")), "scenes.window-tabs: a tab that stays should keep its element");

        async Task PressAsync(FrameworkElement within, string name)
        {
            if (VisualTreeDump.Walk(within).OfType<Button>().FirstOrDefault(b => b.Name == name) is { } button) await ctx.InvokeAsync(button, name);
            else ctx.Expect(false, $"scenes.window-tabs: no {name}");
            await Task.Delay(300);
        }
        await PressAsync(beta, "CloseButton");
        Is("the tabs after closing one", Titles(), "Alpha Gamma Locked");
        Is("the tab after closing the chosen one", Chosen(), "Gamma");
        await PressAsync(strip, "AddButton");
        Is("the tabs after adding one", Titles(), "Alpha Gamma Note 3 Locked");
        Shows("Shows Note 3");

        // A menu for each tab, as a right click, a held finger or the menu key opens it.
        async Task<MenuFlyoutItem?> MenuItemAsync(string title)
        {
            FrameworkElementAutomationPeer.CreatePeerForElement(Tab(title)).ShowContextMenu();
            await Task.Delay(400);
            return ctx.AllIncludingPopups().OfType<MenuFlyoutItem>().FirstOrDefault(i => i.ActualHeight > 0);
        }
        var (placeBefore, parts) = (ctx.BoundsOfText("Shows Note 3"), ctx.TepElements().Count());
        Is("the menu of Alpha", (await MenuItemAsync("Alpha"))?.Text, "Copy Alpha of 3");
        ctx.Expect(ctx.BoundsOfText("Shows Note 3") == placeBefore && ctx.TepElements().Count() == parts, $"scenes.window-tabs: a tab's menu adds nothing to the page ({parts} elements, then {ctx.TepElements().Count()})");
        await ctx.LightDismissAsync();
        var copy = await MenuItemAsync("Gamma");
        Is("the menu of Gamma", copy?.Text, "Copy Gamma of 3");
        if (copy is not null) (FrameworkElementAutomationPeer.CreatePeerForElement(copy).GetPattern(PatternInterface.Invoke) as IInvokeProvider)?.Invoke();
        await ctx.LightDismissAsync();
        Is("the tabs after the menu's item", Titles(), "Alpha Gamma Note 3 Gamma Copy Locked");
        Is("the menu of Alpha, asked for again", (await MenuItemAsync("Alpha"))?.Text, "Copy Alpha of 4");
        await ctx.LightDismissAsync();
        ctx.Expect(await MenuItemAsync("Locked") is null, "scenes.window-tabs: a tab without items has no menu");

        async Task ToggleTabsAsync()
        {
            await ctx.InvokeAsync(VisualTreeDump.Walk(top).OfType<Button>().First(b => VisualTreeDump.TextOf(b) == "Tabs"), "Tabs");
            await Task.Delay(300);
        }
        await ToggleTabsAsync();
        ctx.Expect(Strip() is null, "scenes.window-tabs: without them the title bar should have no strip");
        await ToggleTabsAsync();
        ctx.Expect(Strip() is not null, "scenes.window-tabs: they should come back");

        // An app may answer a wish by closing the window, and then nothing may touch the strip again.
        var store = new TepWinUIStore();
        var other = new TepWinUIWindow("Second", store, new SentMessages());
        store.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "group", "windowTabs": { "canAdd": false, "canMove": false, "selected": "a",
                    "tabs": [ { "key": "a", "title": "One", "isClosable": true }, { "key": "b", "title": "Two", "isClosable": true } ] } } },
                { "op": "setRoot", "handle": 1 }] }
            """);
        other.Activate();
        await Task.Delay(500);
        DependencyObject second = other.Content;
        while (VisualTreeHelper.GetParent(second) is { } above) second = above;
        if (VisualTreeDump.Walk(second).OfType<TabView>().FirstOrDefault() is not { } left)
        {
            ctx.Expect(false, "scenes.window-tabs: a second window should have its own tabs");
            other.Close();
            return;
        }
        // A title that is too long ends in an ellipsis, also after the app has changed it.
        async Task ExpectTitleAsync(string title, bool isTrimmed)
        {
            store.ApplyMutationBatchJson($$"""
                { "abiVersion": 1, "mutations": [
                    { "op": "update", "handle": 1, "widget": { "kind": "group", "windowTabs": { "canAdd": false, "canMove": false, "selected": "a",
                        "tabs": [ { "key": "a", "title": "{{title}}", "isClosable": true }, { "key": "b", "title": "Two", "isClosable": true } ] } } }] }
                """);
            await Task.Delay(400);
            var tab = (TabViewItem)left.TabItems[0];
            var label = VisualTreeDump.Walk(tab).OfType<TextBlock>().FirstOrDefault(t => t.Text == title);
            ctx.Expect(label is { TextTrimming: TextTrimming.CharacterEllipsis } && label.IsTextTrimmed == isTrimmed,
                $"scenes.window-tabs: '{title}' should {(isTrimmed ? "end in an ellipsis" : "be whole")} (trimming {label?.TextTrimming}, trimmed {label?.IsTextTrimmed})");
            ctx.Expect(tab.Header as string == title, $"scenes.window-tabs: the tab's header should be '{title}', not '{tab.Header}'");
        }
        await ExpectTitleAsync("One", false);
        await ExpectTitleAsync("A title with many more words than a tab in the title bar has room for", true);
        await ExpectTitleAsync("Another title with many more words than a tab in the title bar has room for", true);
        await ExpectTitleAsync("One again", false);
        left.SelectedIndex = 1;
        await Task.Delay(300);
        other.Close();
        await Task.Delay(2500);
        ctx.Expect(left.SelectedIndex == 1, "scenes.window-tabs: a closed window's strip should be left alone");
        await CheckRoomBesideTabsAsync(ctx);
        await CheckSelectedTabInSightAsync(ctx);
    }

    /// <summary>
    /// What follows the person's size of text and what doesn't. Windows enlarges the text itself, so how large it is shown
    /// is compared only where that size is set up; the widths that TepWinUI grows are checked anywhere.
    /// </summary>
    private static async Task CheckTextSizesAsync(HarnessContext ctx)
    {
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Text sizes", store, new SentMessages());
        var scale = ctx.Root.XamlRoot.RasterizationScale;
        window.AppWindow.Resize(new Windows.Graphics.SizeInt32((int)(1000 * scale), (int)(600 * scale)));
        store.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vstack", "windowTabs": { "canAdd": false, "canMove": false, "selected": "a",
                    "tabs": [ { "key": "a", "title": "Document 1", "isClosable": true }, { "key": "b", "title": "Two", "isClosable": true } ] } } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Grows", "fontSize": 20 } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Fixed", "fontSize": 20, "fontSizeIsFixed": true } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "AB", "fontSize": 20, "textRuns": [
                    { "text": "A", "fontSize": 20 }, { "text": "B", "fontSize": 20, "fontSizeIsFixed": true } ] } },
                { "op": "create", "handle": 5, "widget": { "kind": "image", "fluentGlyph": "\uE8B7", "fontSize": 20 } },
                { "op": "create", "handle": 6, "widget": { "kind": "image", "fluentGlyph": "\uE8B7", "fontSize": 20, "fontSizeIsFixed": true } },
                { "op": "create", "handle": 7, "widget": { "kind": "text", "text": "Badged", "badgeText": "132" } },
                { "op": "create", "handle": 9, "widget": { "kind": "button", "title": "Folder", "fluentGlyph": "\uE8B7", "fontSize": 20 } },
                { "op": "create", "handle": 8, "widget": { "kind": "canvas", "width": 200, "height": 100, "canvasColors": ["#FFFF0000", "#FFFF0000", "#FFFF0000", "#FFFF0000"],
                    "canvasCommands": [
                        { "drawText": { "text": "label", "at": { "x": 50, "y": 20 }, "fontSize": 20 } },
                        { "drawText": { "text": "fixed label", "at": { "x": 150, "y": 20 }, "fontSize": 20, "fixed": true } },
                        { "styledText": { "_0": { "runs": [ { "text": "part", "size": 20 }, { "text": "fixed part", "size": 20, "fixed": true } ] }, "at": { "x": 100, "y": 70 }, "anchor": { "x": 0.5, "y": 0.5 } } } ] } },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7, 8, 9] },
                { "op": "setRoot", "handle": 1 }] }
            """);
        window.Activate();
        await Task.Delay(900);
        DependencyObject top = window.Content;
        while (VisualTreeHelper.GetParent(top) is { } above) top = above;
        T Element<T>(ulong handle) where T : class => window.Renderer.TryGetElement(handle, out var element) && element is T found ? found : throw new InvalidOperationException($"no {typeof(T).Name} for {handle}");
        var isLarge = TepWinUIApplication.ReadSystemTextScale() >= 1.5;
        void Compare(string what, double grows, double stays) =>
            ctx.Expect(isLarge ? grows > stays * 1.2 : Math.Abs(grows - stays) < 0.1, $"a11y.fixed-size: {what}: {grows:0.0} beside {stays:0.0} of a fixed size (large: {isLarge})");
        try
        {
            var (growing, still) = (Element<TextBlock>(2), Element<TextBlock>(3));
            ctx.Expect(growing.IsTextScaleFactorEnabled && !still.IsTextScaleFactorEnabled, "a11y.fixed-size: only a size of the app's own should stay");
            Compare("a text", growing.ActualHeight, still.ActualHeight);
            var runs = Element<TextBlock>(4).Inlines.OfType<Microsoft.UI.Xaml.Documents.Run>().Select(run => run.IsTextScaleFactorEnabled);
            ctx.Expect(runs.SequenceEqual(new[] { true, false }), "a11y.fixed-size: each part of a text should be as its own font says");
            var (symbol, stillSymbol) = (Element<FontIcon>(5), Element<FontIcon>(6));
            var labelSymbol = VisualTreeDump.Walk(Element<Button>(9)).OfType<FontIcon>().First();
            var drawn = VisualTreeDump.Walk(top).OfType<TextBlock>().ToList();
            var parts = drawn.SelectMany(t => t.Inlines.OfType<Microsoft.UI.Xaml.Documents.Run>()).ToList();
            ctx.Expect(drawn.Any(t => t.Text == "label" && t.IsTextScaleFactorEnabled) && drawn.Any(t => t.Text == "fixed label" && !t.IsTextScaleFactorEnabled),
                "a11y.fixed-size: a drawn label should be as its own font says");
            ctx.Expect(parts.Any(p => p.Text == "part" && p.IsTextScaleFactorEnabled) && parts.Any(p => p.Text == "fixed part" && !p.IsTextScaleFactorEnabled),
                "a11y.fixed-size: each part of a drawn text should be as its own font says");
            double Drawn(string mark) { using var text = System.Text.Json.JsonDocument.Parse($$"""{ "runs": [ { "text": "Drawn", "size": 20{{mark}} } ] }"""); return TepCanvasText.LayoutOf(TepCanvasText.Block(text.RootElement)).Height; }
            Compare("a drawn text", Drawn(""), Drawn(""", "fixed": true"""));

            var badge = VisualTreeDump.Walk(top).OfType<InfoBadge>().First();
            var number = VisualTreeDump.Walk(badge).OfType<TextBlock>().First(t => t.Text == "132");
            ctx.Expect(number.DesiredSize.Height <= badge.ActualHeight && !number.IsTextScaleFactorEnabled,
                $"a11y.badge: the number should be whole inside its badge ({number.DesiredSize.Height:0.0} in {badge.ActualHeight:0.0})");

            var tab = (TabViewItem)VisualTreeDump.Walk(top).OfType<TabView>().First().TabItems[0];
            var tabs = new List<double>();
            var heights = new List<double>();
            var symbols = new List<double>();
            var title = VisualTreeDump.Walk(tab).OfType<TextBlock>().First(t => t.Text == "Document 1");
            var container = VisualTreeDump.Walk(tab).OfType<Grid>().First(g => g.Name == "TabContainer");
            var strip = VisualTreeDump.Walk(top).OfType<TabView>().First();
            foreach (var size in new[] { 1, 2.25, 1 })
            {
                TepWinUIApplication.ReadTextScale = () => size;
                TepWinUIApplication.SyncAccessibility();
                await Task.Delay(300);
                tabs.Add((double)Application.Current.Resources["TabViewItemMinWidth"]);
                symbols.AddRange(new[] { Math.Round(symbol.FontSize, 1), Math.Round(labelSymbol.FontSize, 1), stillSymbol.FontSize });
                var isShown = TepWinUIApplication.ReadSystemTextScale();
                if (isShown != 1 && isShown != size) continue;
                // Only the app has been told this size, so the title gets the one that Windows would show it in.
                if (isShown == 1) title.FontSize = TepWinUIApplication.ShownTextSize(12);
                await Task.Delay(200);
                if (size == 1) heights.Add(Math.Round(tab.ActualHeight));
                double Top(FrameworkElement element) => element.TransformToVisual(strip).TransformPoint(default).Y;
                ctx.Expect(Top(title) >= Top(container) - 0.5 && Top(title) + title.ActualHeight <= Top(container) + container.ActualHeight + 0.5
                    && Top(container) >= 0 && Top(container) + container.ActualHeight <= strip.ActualHeight + 0.5,
                    $"a11y.tab-title: at a text size of {size} the title should be whole in its tab, and the tab in the title bar: title {Top(title):0.0} to {Top(title) + title.ActualHeight:0.0}, tab {Top(container):0.0} to {Top(container) + container.ActualHeight:0.0}, bar {strip.ActualHeight:0.0}");
                var grip = (FrameworkElement)strip.TabStripFooter;
                ctx.Expect(grip.ActualHeight >= 32 && Top(grip) + grip.ActualHeight >= 39, $"a11y.tab-title: at a text size of {size} the title bar beside the tabs should still move the window: {Top(grip):0.0}, {grip.ActualHeight:0.0} high");
            }
            ctx.Expect(symbols.SequenceEqual(new[] { 20, 20, 20, 32.3, 32.3, 20, 20, 20, 20 }),
                $"a11y.fixed-size: a symbol and a button's should be as large as text is shown, and one of a fixed size should stay ({string.Join(", ", symbols)})");
            ctx.Expect(heights.All(height => height == 32), $"a11y.tab-title: a tab should be as high as WinUI's at the usual size ({string.Join(", ", heights)})");
            ctx.Expect(tabs.SequenceEqual(new[] { 100, 162.5, 100 }), $"a11y.tab-width: a tab's least width should have room for a larger title, and be WinUI's own otherwise ({string.Join(", ", tabs)})");
        }
        finally
        {
            TepWinUIApplication.ReadTextScale = TepWinUIApplication.ReadSystemTextScale;
            TepWinUIApplication.SyncAccessibility();
            window.Close();
        }
    }

    /// <summary>With more tabs than fit, the selected one stays in sight when the window gets narrower.</summary>
    private static async Task CheckSelectedTabInSightAsync(HarnessContext ctx)
    {
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Narrower", store, new SentMessages());
        void Resize(int width)
        {
            var scale = ctx.Root.XamlRoot.RasterizationScale;
            window.AppWindow.Resize(new Windows.Graphics.SizeInt32((int)(width * scale), (int)(500 * scale)));
        }
        void Show(string op, IEnumerable<int> numbers, string after = "")
        {
            var tabs = string.Join(",", numbers.Select(i => $$"""{ "key": "t{{i}}", "title": "Document {{i}}", "isClosable": true }"""));
            store.ApplyMutationBatchJson($$"""
                { "abiVersion": 1, "mutations": [
                    { "op": "{{op}}", "handle": 1, "widget": { "kind": "group", "windowTabs": { "canAdd": true, "canMove": false, "selected": "t8", "tabs": [ {{tabs}} ] } } }{{after}}] }
                """);
        }
        Resize(1000);
        Show("create", Enumerable.Range(1, 8), """, { "op": "setRoot", "handle": 1 }""");
        window.Activate();
        await Task.Delay(900);
        DependencyObject top = window.Content;
        while (VisualTreeHelper.GetParent(top) is { } above) top = above;
        var strip = VisualTreeDump.Walk(top).OfType<TabView>().First();
        var scroller = VisualTreeDump.Walk(strip).OfType<ScrollViewer>().First(s => s.Name == "ScrollViewer");
        var add = VisualTreeDump.Walk(strip).OfType<Button>().First(b => b.Name == "AddButton");
        add.Focus(FocusState.Programmatic);
        string? Sight()
        {
            var tab = (TabViewItem)strip.SelectedItem;
            var left = tab.TransformToVisual(scroller).TransformPoint(new Windows.Foundation.Point(0, 0)).X;
            return left >= -1 && left + tab.ActualWidth <= scroller.ActualWidth + 1 ? null : $"{left:F0} to {left + tab.ActualWidth:F0} of {scroller.ActualWidth:F0}, scrolled by {scroller.HorizontalOffset:F0}";
        }
        foreach (var width in new[] { 850, 700, 560, 1000, 600 })
        {
            Resize(width);
            await Task.Delay(500);
            ctx.Expect(Sight() is null, $"scenes.window-tabs: the selected tab should be in sight, {width} wide: {Sight()}");
        }
        ctx.Expect(ReferenceEquals(Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(strip.XamlRoot), add), "scenes.window-tabs: the focus should stay where it was");

        // Scrolled away by the person, another tab closed: no jump.
        scroller.ChangeView(0, null, null, true);
        await Task.Delay(300);
        ctx.Expect(Sight() is not null, "scenes.window-tabs: the selected tab should be scrolled away now");
        Show("update", new[] { 1, 3, 4, 5, 6, 7, 8 });
        await Task.Delay(500);
        ctx.Expect(scroller.HorizontalOffset < 1, $"scenes.window-tabs: closing another tab should leave the strip where it was, not scroll it by {scroller.HorizontalOffset:F0}");
        window.Close();
    }

    /// <summary>The strip's arrow and + stay clear of the window's own buttons, however many tabs there are and whatever width it has.</summary>
    private static async Task CheckRoomBesideTabsAsync(HarnessContext ctx)
    {
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Many", store, new SentMessages());
        void Resize(int width)
        {
            var scale = ctx.Root.XamlRoot.RasterizationScale;
            window.AppWindow.Resize(new Windows.Graphics.SizeInt32((int)(width * scale), (int)(500 * scale)));
        }
        void Show(string op, int count, string after = "")
        {
            var tabs = string.Join(",", Enumerable.Range(1, count).Select(i => $$"""{ "key": "t{{i}}", "title": "Document {{i}}", "isClosable": true }"""));
            store.ApplyMutationBatchJson($$"""
                { "abiVersion": 1, "mutations": [
                    { "op": "{{op}}", "handle": 1, "widget": { "kind": "group", "windowTabs": { "canAdd": true, "canMove": false, "selected": "t1", "tabs": [ {{tabs}} ] } } }{{after}}] }
                """);
        }
        Resize(960);
        Show("create", 15, """, { "op": "setRoot", "handle": 1 }"""); // more than fit from the start
        window.Activate();
        await Task.Delay(900);
        DependencyObject top = window.Content;
        while (VisualTreeHelper.GetParent(top) is { } above) top = above;
        var strip = VisualTreeDump.Walk(top).OfType<TabView>().First();
        void ExpectRoom(string when)
        {
            Windows.Foundation.Rect Place(FrameworkElement e) => e.TransformToVisual(null).TransformBounds(new Windows.Foundation.Rect(0, 0, e.ActualWidth, e.ActualHeight));
            var add = Place(VisualTreeDump.Walk(strip).OfType<FrameworkElement>().First(e => e.Name == "AddButton"));
            var last = Place((TabViewItem)strip.TabItems[^1]);
            var width = strip.XamlRoot.Size.Width;
            var buttons = window.AppWindow.TitleBar.RightInset / strip.XamlRoot.RasterizationScale; // in pixels of the screen
            var state = $"{when}, {width:F0} px wide: + is at {add.Left:F0} to {add.Right:F0}, the last tab ends at {last.Right:F0}, the window's buttons take {buttons:F0}";
            ctx.Expect(buttons > 100 && add.Right <= width - buttons, $"scenes.window-tabs: the strip should end before the window's buttons: {state}");
            if (last.Right <= add.Left) ctx.Expect(add.Left - last.Right < 12, $"scenes.window-tabs: + should follow the last tab: {state}");
        }
        // The strip places its last tabs later, and much later on a slow PC.
        for (var i = 0; i < 30 && ((TabViewItem)strip.TabItems[^1]).TransformToVisual(null).TransformPoint(default).X < 100; i++) await Task.Delay(100);
        ExpectRoom("15 tabs from the start");
        foreach (var (count, width) in new[] { (15, 1200), (15, 500), (15, 960), (7, 960), (6, 960), (8, 700), (8, 1200), (3, 1200) })
        {
            Resize(width);
            Show("update", count);
            await Task.Delay(600);
            ExpectRoom($"{count} tabs");
        }
        window.Close();
    }

    /// <summary>search.suggestions: over what is found while the field is used, and only if there are any.</summary>
    private static async Task CheckSearchSuggestionsAsync(HarnessContext ctx)
    {
        if (ctx.Find<AutoSuggestBox>(_ => true) is not { } box || VisualTreeDump.Walk(box).OfType<TextBox>().FirstOrDefault() is not { } field ||
            ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Elsewhere") is not { } elsewhere)
        {
            ctx.Expect(false, "search.suggestions: no search field, or no button beside it");
            return;
        }
        async Task ExpectAsync(string after, params string[] names)
        {
            await Task.Delay(800); // they stay for a moment, for a click on one
            var shown = new[] { "Apple", "Apricot", "Grape" }.Where(n => ctx.HasText("Try " + n)).ToArray();
            ctx.Expect(shown.SequenceEqual(names), $"search.suggestions: {after}, [{string.Join(", ", shown)}] are shown, not [{string.Join(", ", names)}]");
        }
        elsewhere.Focus(FocusState.Programmatic);
        await ExpectAsync("before the field is used");
        field.Focus(FocusState.Programmatic);
        await ExpectAsync("with the focus in the field", "Apple", "Apricot", "Grape");
        await ctx.CaptureAsync("suggesting");
        elsewhere.Focus(FocusState.Programmatic);
        await ExpectAsync("with the focus elsewhere");

        field.Focus(FocusState.Programmatic);
        await ctx.SetTextAsync(field, "ap", "search field");
        await ExpectAsync("with 'ap' in the field", "Apple", "Apricot");
        if (VisualTreeDump.Walk(box).OfType<Button>().FirstOrDefault(b => b.Name == "QueryButton") is { } glass) await ctx.InvokeAsync(glass, "magnifying glass");
        await ExpectAsync("once searched");
        ctx.ExpectText("Searched for ap, field ap");

        // Nothing starts with 'x': what was found stays in view, without an empty panel over it.
        await ctx.SetTextAsync(field, "x", "search field");
        await ExpectAsync("with 'x' in the field");
        ctx.Expect(!VisualTreeDump.Walk(ctx.Root).OfType<Border>().Any(b => b.Background is SolidColorBrush && b.ActualHeight > 100 && b.ActualWidth > 200 && string.IsNullOrEmpty(VisualTreeDump.TextOf(b))),
            "search.suggestions: an empty panel is over what was found");

        // A click on one takes the focus with it, searches for it and puts them away.
        async Task ChooseAsync(string typed, string name)
        {
            await ctx.SetTextAsync(field, typed, "search field");
            await ExpectAsync($"with '{typed}' in the field", name);
            if (ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains("Try " + name) == true) is { } suggestion)
            {
                suggestion.Focus(FocusState.Programmatic);
                await ctx.InvokeAsync(suggestion, "Try " + name);
            }
            await ExpectAsync("once one is chosen");
            ctx.ExpectText($"Searched for {name}, field {name}");
            ctx.Expect(field.SelectionStart == name.Length, $"search.suggestions: typing would go on at {field.SelectionStart}, not after the chosen text");
        }
        await ChooseAsync("gr", "Grape");

        // search.focus: the app gives the field the focus and takes it back; typing doesn't move it.
        elsewhere.Focus(FocusState.Programmatic);
        await Task.Delay(300);
        ctx.ExpectText("not searching");
        await ctx.InvokeButtonAsync("Search now");
        await Task.Delay(300);
        ctx.Expect(field.FocusState != FocusState.Unfocused, "search.focus: the field should have the focus that the app gave it");
        ctx.ExpectText("searching");
        foreach (var typed in new[] { "a", "ap", "apr" })
        {
            field.Text = typed;
            field.SelectionStart = typed.Length;
            await Task.Delay(300);
            ctx.Expect(field.FocusState != FocusState.Unfocused && field.SelectionStart == typed.Length && field.Text == typed,
                $"search.focus: after '{typed}' the field has '{field.Text}', the cursor at {field.SelectionStart}, focus {field.FocusState}");
        }
        await ctx.InvokeButtonAsync("Leave the field");
        await Task.Delay(300);
        ctx.Expect(field.FocusState == FocusState.Unfocused, "search.focus: the app took the focus from the field");
        ctx.ExpectText("not searching");
        // The person's own focus stays, whatever the app shows meanwhile.
        field.Focus(FocusState.Programmatic);
        await Task.Delay(500);
        ctx.Expect(field.FocusState != FocusState.Unfocused, "search.focus: the field should keep the focus that it was given");
        ctx.ExpectText("searching");

        // The same for a field whose focus the app doesn't ask about.
        await ctx.InvokeButtonAsync("Another field");
        await Task.Delay(300);
        if (ctx.Find<AutoSuggestBox>(b => b != box) is not { } other || VisualTreeDump.Walk(other).OfType<TextBox>().FirstOrDefault() is not { } inner)
        {
            ctx.Expect(false, "search.focus: no other field");
            return;
        }
        field = inner;
        field.Focus(FocusState.Programmatic);
        await ChooseAsync("apr", "Apricot");
    }

    private static string[] Suggested(HarnessContext ctx) =>
        VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).Where(p => p.Child is not null).SelectMany(p => VisualTreeDump.Walk(p.Child))
            .OfType<TextBlock>().Select(t => t.Text).Where(t => t.StartsWith("Try ", StringComparison.Ordinal) || t.StartsWith("Last ", StringComparison.Ordinal)).ToArray();

    /// <summary>textfield.suggestions: over the page, beside the field and as wide, while it is used.</summary>
    private static async Task CheckTextSuggestionsAsync(HarnessContext ctx)
    {
        if (ctx.Find<TextBox>(b => b.PlaceholderText == "Fruit") is not { } field || ctx.Find<TextBox>(b => b.PlaceholderText == "Last") is not { } last ||
            ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Elsewhere") is not { } elsewhere)
        {
            ctx.Expect(false, "textfield.suggestions: a field or the button is missing");
            return;
        }
        async Task ExpectAsync(string after, params string[] names)
        {
            await Task.Delay(800); // they stay for a moment, for a click on one
            var shown = Suggested(ctx);
            ctx.Expect(shown.SequenceEqual(names), $"textfield.suggestions: {after}, [{string.Join(", ", shown)}] are shown, not [{string.Join(", ", names)}]");
        }
        FrameworkElement? Surface() => VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).Select(p => p.Child).OfType<FlyoutPresenter>().FirstOrDefault();
        Windows.Foundation.Rect InWindow(FrameworkElement e) => e.TransformToVisual(null).TransformBounds(new Windows.Foundation.Rect(0, 0, e.ActualWidth, e.ActualHeight));
        void ExpectPlace(TextBox of, bool isBelow)
        {
            if (Surface() is not { } surface) return; // told above
            var (at, over) = (InWindow(of), InWindow(surface));
            ctx.Expect(Math.Abs(over.Left - at.Left) < 1 && Math.Abs(over.Width - at.Width) < 1, $"textfield.suggestions: at {over}, not as wide as the field at {at}");
            var gap = isBelow ? over.Top - at.Bottom : at.Top - over.Bottom;
            ctx.Expect(gap is >= 0 and < 12, $"textfield.suggestions: at {over}, not right {(isBelow ? "below" : "above")} the field at {at}");
        }

        elsewhere.Focus(FocusState.Programmatic);
        await ExpectAsync("before a field is used");
        var before = ctx.BoundsOf(elsewhere);
        field.Focus(FocusState.Programmatic);
        await ExpectAsync("with the focus in the field", "Try Apple", "Try Apricot", "Try Grape");
        ExpectPlace(field, true);
        ctx.Expect(ctx.BoundsOf(elsewhere) == before, $"textfield.suggestions: what is below the field moved from {before} to {ctx.BoundsOf(elsewhere)}");
        ctx.Expect(field.FocusState != FocusState.Unfocused, "textfield.suggestions: they took the focus from the field");
        await ctx.CaptureAsync("suggesting");

        // While someone types, they follow the text, and the field keeps the focus and the cursor.
        foreach (var (typed, names) in new[] { ("a", new[] { "Try Apple", "Try Apricot" }), ("ap", new[] { "Try Apple", "Try Apricot" }), ("apr", new[] { "Try Apricot" }) })
        {
            field.Text = typed;
            field.SelectionStart = typed.Length;
            await ExpectAsync($"with '{typed}' in the field", names);
            ctx.Expect(field.FocusState != FocusState.Unfocused && field.SelectionStart == typed.Length, $"textfield.suggestions: after '{typed}' the cursor is at {field.SelectionStart}, focus {field.FocusState}");
        }
        ExpectPlace(field, true);

        // One is chosen: it fills the field, which keeps the focus, and they go.
        var choice = VisualTreeDump.Walk(Surface() ?? ctx.Root).OfType<Button>().FirstOrDefault(b => VisualTreeDump.TextOf(b)?.Contains("Try Apricot") == true);
        ctx.Expect(choice is { AllowFocusOnInteraction: false }, "textfield.suggestions: a click on one would take the focus from the field");
        if (choice is not null) await ctx.InvokeAsync(choice, "Try Apricot");
        await ExpectAsync("once one is chosen");
        ctx.ExpectText("Fruit: Apricot, used");
        ctx.Expect(field.FocusState != FocusState.Unfocused, "textfield.suggestions: the field lost the focus to the one that was chosen");
        ctx.Expect(field.SelectionStart == "Apricot".Length, $"textfield.suggestions: typing would go on at {field.SelectionStart}, not after the chosen text");

        // From the keyboard, with the focus in the suggestions: the field gets it back.
        await ctx.SetTextAsync(field, "g", "Fruit");
        await ExpectAsync("with 'g' in the field", "Try Grape");
        await ctx.SetTextAsync(field, "x", "Fruit");
        await ExpectAsync("with 'x' in the field");
        ctx.Expect(Surface() is null, "textfield.suggestions: an empty panel is shown");
        elsewhere.Focus(FocusState.Programmatic);
        await Task.Delay(800);
        ctx.ExpectText("Fruit: x, unused");

        // At the bottom of the window they are above the field.
        last.Focus(FocusState.Programmatic);
        await ExpectAsync("with the focus in the last field", "Last Apple", "Last Apricot", "Last Grape");
        ExpectPlace(last, false);
        await ctx.CaptureAsync("above");
        elsewhere.Focus(FocusState.Programmatic);
        await ExpectAsync("with the focus elsewhere");
    }

    /// <summary>textfield.suggestions with the keyboard: real keys, so the window must be in front.</summary>
    private static async Task CheckSuggestionKeysAsync(HarnessContext ctx)
    {
        if (ctx.Find<TextBox>(b => b.PlaceholderText == "Fruit") is not { } field)
        {
            ctx.Expect(false, "textfield.suggestions: no field");
            return;
        }
        string? Focused() => Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot) is DependencyObject at ? at is TextBox box ? box.PlaceholderText : VisualTreeDump.TextOf(at) : null;
        async Task PressAsync(Windows.System.VirtualKey key, string focused)
        {
            await ctx.PressKeyAsync(key);
            await Task.Delay(700); // longer than they stay without the focus
            ctx.Expect(Focused()?.Contains(focused) == true, $"textfield.suggestions: after {key} the focus is in '{Focused()}', not '{focused}'");
        }
        field.Focus(FocusState.Programmatic);
        await Task.Delay(500);
        await PressAsync(Windows.System.VirtualKey.Down, "Try Apple");
        await PressAsync(Windows.System.VirtualKey.Down, "Try Apricot");
        ctx.Expect(Suggested(ctx).Length == 3, "textfield.suggestions: they went while the focus was in them");
        await PressAsync(Windows.System.VirtualKey.Up, "Try Apple");
        await PressAsync(Windows.System.VirtualKey.Up, "Fruit");
        await PressAsync(Windows.System.VirtualKey.Down, "Try Apple");
        await PressAsync(Windows.System.VirtualKey.Enter, "Fruit");
        ctx.ExpectText("Fruit: Apple, used");
        ctx.Expect(Suggested(ctx).Length == 0, "textfield.suggestions: they are still shown once one was chosen");
        await PressAsync(Windows.System.VirtualKey.Back, "Fruit");
        ctx.Expect(Suggested(ctx).SequenceEqual(new[] { "Try Apple" }), $"textfield.suggestions: for 'Appl' [{string.Join(", ", Suggested(ctx))}] are shown");
        await PressAsync(Windows.System.VirtualKey.Escape, "Fruit");
        ctx.Expect(Suggested(ctx).Length == 0, "textfield.suggestions: Escape puts them away");
    }

    private static async Task CheckTextEditingAsync(HarnessContext ctx)
    {
        var editors = ctx.TepElements().OfType<TepRichEditor>().ToList();
        var field = ctx.Find<TextBox>(b => b.PlaceholderText == "Plain");
        if (editors.Count != 2 || field is null)
        {
            ctx.Expect(false, $"textediting: {editors.Count} editors with styles, field {field is not null}");
            return;
        }
        var editor = editors[0];
        string Shown(string start) => ctx.Find<TextBlock>(t => t.Text.StartsWith(start, StringComparison.Ordinal))?.Text ?? "";
        Microsoft.UI.Text.ITextCharacterFormat Look(TepRichEditor of, int start, int end) => of.Document.GetRange(start, end).CharacterFormat;
        Button? Named(string title) => ctx.Find<Button>(b => Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(b)?.GetName() == title);
        async Task PressAsync(string title)
        {
            await ctx.InvokeAsync(Named(title)!, title);
            await Task.Delay(200);
        }

        // controls.button-symbol: a symbol beside the title, or alone and with the title as its name.
        FontIcon? SymbolOf(string title) => Named(title) is { } button ? VisualTreeDump.Walk(button).OfType<FontIcon>().FirstOrDefault(i => i.ActualWidth > 0) : null;
        ctx.Expect(SymbolOf("Select two") is not null && ctx.TextBlockWith("Select two") is { ActualWidth: > 0 }, "controls.button-symbol: 'Select two' shows its symbol and title");
        foreach (var title in new[] { "Previous", "Next", "Done" })
            ctx.Expect(SymbolOf(title) is not null && ctx.TextBlockWith(title) is null, $"controls.button-symbol: '{title}' shows its symbol alone");

        // textediting.styles: "a bold and red end", and the usual look between.
        ctx.Expect(editor.PlainText == "a bold and red end", $"textediting.styles: the text is '{editor.PlainText}'");
        ctx.Expect(Look(editor, 2, 6).Weight == 700 && Look(editor, 0, 2).Weight == 400, $"textediting.styles: 'bold' weighs {Look(editor, 2, 6).Weight}, 'a ' {Look(editor, 0, 2).Weight}");
        ctx.Expect(Look(editor, 11, 14).ForegroundColor == Microsoft.UI.Colors.Red, $"textediting.styles: 'red' is {Look(editor, 11, 14).ForegroundColor}");
        var usual = Look(editor, 0, 1).ForegroundColor;
        var isDark = editor.ActualTheme == ElementTheme.Dark;
        ctx.Expect(isDark ? usual.R > 200 : usual.R < 60, $"textediting.styles: the usual text is {usual} in the {editor.ActualTheme} theme");
        ctx.Expect(Math.Abs(Look(editor, 0, 1).Size * 4 / 3 - editor.FontSize) < 0.5, $"textediting.styles: the text is {Look(editor, 0, 1).Size} points, the editor {editor.FontSize}");
        editor.Focus(FocusState.Programmatic);
        await Task.Delay(300);
        ctx.Expect(Look(editor, 11, 14).ForegroundColor == Microsoft.UI.Colors.Red, $"textediting.styles: with the focus, 'red' is {Look(editor, 11, 14).ForegroundColor}");
        ctx.Root.RequestedTheme = isDark ? ElementTheme.Light : ElementTheme.Dark;
        await Task.Delay(500);
        var other = Look(editor, 0, 1).ForegroundColor;
        ctx.Expect(isDark ? other.R < 60 : other.R > 200, $"textediting.styles: in the other theme the usual text is {other}");
        ctx.Expect(Look(editor, 11, 14).ForegroundColor == Microsoft.UI.Colors.Red && Look(editor, 2, 6).Weight == 700, "textediting.styles: in the other theme the parts look as before");
        ctx.Root.RequestedTheme = ElementTheme.Default;
        await Task.Delay(500);
        ctx.Expect(!editor.Document.CanUndo(), "textediting.undo: there is nothing to undo at first");

        // textediting.selection: the app knows what is selected, and styles just that. It stays selected.
        editor.Document.Selection.SetRange(7, 10);
        await Task.Delay(200);
        await PressAsync("Bold");
        ctx.Expect(Shown("Styled:") == "Styled: a |bold*| |and*| |red| end", $"textediting.selection: Bold on 'and' gave '{Shown("Styled:")}'");
        ctx.Expect(Look(editor, 7, 10).Weight == 700, "textediting.selection: 'and' is bold on the screen");
        ctx.Expect(editor.Selected == (7, 10), $"textediting.selection: {editor.Selected} is selected, not (7, 10)");

        // textediting.typing: new text looks as what it is typed after, and its undoing passes over the looks.
        editor.Document.Selection.SetRange(6, 6);
        editor.Document.Selection.TypeText("er");
        await Task.Delay(300);
        ctx.Expect(Shown("Styled:") == "Styled: a |bolder*| |and*| |red| end", $"textediting.typing: typing gave '{Shown("Styled:")}'");
        ctx.Expect(Look(editor, 2, 8).Weight == 700, $"textediting.typing: 'bolder' weighs {Look(editor, 2, 8).Weight}");
        ctx.Expect(editor.Selected == (8, 8), $"textediting.typing: the cursor is at {editor.Selected}, not 8");
        editor.UndoTyping();
        await Task.Delay(300);
        ctx.Expect(Shown("Styled:") == "Styled: a |bold*| |and*| |red| end", $"textediting.undo: undoing gave '{Shown("Styled:")}'");
        editor.RedoTyping();
        await Task.Delay(300);
        ctx.Expect(Shown("Styled:") == "Styled: a |bolder*| |and*| |red| end", $"textediting.undo: redoing gave '{Shown("Styled:")}'");

        // textediting.field: a field's selection, both ways.
        await PressAsync("Select two");
        ctx.Expect(field.SelectedText == "two", $"textediting.field: '{field.SelectedText}' is selected, not 'two'");
        field.Select(0, 3);
        await Task.Delay(200);
        ctx.Expect(Shown("Selected:") == "Selected: [one]", $"textediting.field: the app knows of '{Shown("Selected:")}'");
        await PressAsync("Select two");
        ctx.Expect(field.SelectedText == "two", $"textediting.field: asked again, '{field.SelectedText}' is selected");

        // textediting.find: matches are marked in the text and the current one differently.
        var found = editors[1];
        if (ctx.Find<TextBox>(b => b.PlaceholderText == "Find") is not { } query)
        {
            ctx.Expect(false, "textediting.find: no field for what to find");
            return;
        }
        query.Text = "cat";
        await Task.Delay(400);
        var marks = new[] { (2, 5), (16, 19), (9, 12) }.Select(r => Look(found, r.Item1, r.Item2).BackgroundColor).ToList();
        ctx.Expect(marks.Distinct().Count() == 3, $"textediting.find: 'cat', 'Cat' and 'dog' have the backgrounds {string.Join(", ", marks)}");
        ctx.Expect(found.Selected == (2, 5), $"textediting.find: {found.Selected} is selected, not (2, 5)");
        query.Text = "";
        await Task.Delay(400);
        ctx.Expect(Look(found, 2, 5).BackgroundColor == marks[2], "textediting.find: with nothing to find, no text is marked");
    }

    /// <summary>TepKeysDemoView: a key goes to the innermost view first, and no further once it is handled.</summary>
    private static async Task CheckKeysAsync(HarnessContext ctx)
    {
        Button? Named(string text) => ctx.AllIncludingPopups().OfType<Button>().FirstOrDefault(b => VisualTreeDump.TextOf(b)?.Contains(text) == true);
        async Task PressAsync(string focused, Windows.System.VirtualKey key, string expected, string why, int repeats = 0)
        {
            ctx.Expect(Named(focused)?.Focus(FocusState.Keyboard) == true, $"stateflow.keys: '{focused}' should take the focus");
            await Task.Delay(200);
            await ctx.PressKeyAsync(key, repeats: repeats);
            await Task.Delay(200);
            var shown = ctx.Find<TextBlock>(t => t.Text.StartsWith("Keys: ", StringComparison.Ordinal))?.Text;
            ctx.Expect(shown == "Keys: " + expected, $"stateflow.keys: {why} ('{shown}', not '{expected}')");
        }
        string Shown(string start) => ctx.Find<TextBlock>(t => t.Text.StartsWith(start, StringComparison.Ordinal))?.Text[start.Length..] ?? "";
        async Task TypeAsync(Control? into, Windows.System.VirtualKey key, string heard, string fields)
        {
            var before = Shown("Heard:");
            ctx.Expect(into?.Focus(FocusState.Keyboard) == true, $"stateflow.typed-keys: the control for {key} should take the focus");
            await Task.Delay(200);
            await ctx.PressKeyAsync(key);
            await Task.Delay(200);
            ctx.Expect(Shown("Heard:")[before.Length..] == heard, $"stateflow.typed-keys: {key} should be heard by{heard}, not by{Shown("Heard:")[before.Length..]}");
            // Caps Lock may be on.
            ctx.Expect(string.Equals(Shown("Fields: "), fields, StringComparison.OrdinalIgnoreCase), $"stateflow.typed-keys: after {key} the fields should have '{fields}', not '{Shown("Fields: ")}'");
        }
        const Windows.System.VirtualKey a = Windows.System.VirtualKey.A, x = Windows.System.VirtualKey.X, up = Windows.System.VirtualKey.Up;
        await TypeAsync(ctx.Find<TextBox>(_ => true), a, " outer a typed inner a typed", "a, 0 secret");
        await TypeAsync(ctx.Find<TextBox>(_ => true), x, " outer x typed", "a, 0 secret");
        await TypeAsync(ctx.Find<TextBox>(_ => true), up, " outer up typed inner up typed", "a, 0 secret");
        await TypeAsync(ctx.Find<PasswordBox>(_ => true), a, " outer a typed inner a typed", "a, 1 secret");
        await TypeAsync(ctx.Find<PasswordBox>(_ => true), x, " outer x typed", "a, 1 secret");
        await TypeAsync(Named("Beside the fields"), a, " inner a outer a", "a, 1 secret");

        // stateflow.delete-keys: Backspace and Delete are two keys, and only Delete is the delete command.
        foreach (var (key, erased) in new[] { (Windows.System.VirtualKey.Back, " back"), (Windows.System.VirtualKey.Delete, " back forward deletes") })
        {
            Named("Erases")?.Focus(FocusState.Keyboard);
            await Task.Delay(100);
            await ctx.PressKeyAsync(key);
            await Task.Delay(200);
            ctx.Expect(Shown("Erased:") == erased, $"stateflow.delete-keys: after {key} it should say '{erased}', not '{Shown("Erased:")}'");
        }

        ctx.Expect(Named("Phases")?.Focus(FocusState.Keyboard) == true, "stateflow.key-phases: the button should take the focus");
        await Task.Delay(200);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.H, repeats: 2);
        await Task.Delay(200);
        ctx.Expect(Shown("Phases:") == " down repeat repeat up", $"stateflow.key-phases: H held and let go should be heard as down, twice repeated and up, not as{Shown("Phases:")}");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Space);
        ctx.Expect(Shown("Phases:") == " down repeat repeat up pressed", $"stateflow.key-phases: Space on a button should press it, and neither part of it go to the view around it: {Shown("Phases:")}");

        bool Has(string text) => ctx.Find<TextBlock>(t => t.Text == text) is not null;
        await ctx.HoldKeyAsync(Windows.System.VirtualKey.Shift, async () =>
        {
            ctx.Expect(Has("With Shift") && !Has("Plain"), "stateflow.held-keys: the other view should show while Shift is held");
            await ctx.HoldKeyAsync(Windows.System.VirtualKey.Control, () => Task.CompletedTask);
        });
        ctx.Expect(Has("Plain") && !Has("With Shift"), "stateflow.held-keys: the view should be back once Shift is let go");
        // Alt first: that key alone comes as a system key. With no other key it would move the focus to the title bar.
        await ctx.HoldKeyAsync(Windows.System.VirtualKey.Menu, () => ctx.HoldKeyAsync(Windows.System.VirtualKey.Control, () => Task.CompletedTask));
        ctx.Expect(Shown("Held:") == " 1 3 1 0 4 6 4 0", $"stateflow.held-keys: Shift, Control and Alt should come and go one by one, not as{Shown("Held:")}");
        var before = Shown("Held:").Length;
        await ctx.HoldKeyAsync(Windows.System.VirtualKey.Shift, async () =>
        {
            var other = new Window();
            other.Activate();
            await Task.Delay(500);
            ctx.Expect(Shown("Held:")[before..] == " 1 0", $"stateflow.held-keys: no key should count as held once another window has the keyboard:{Shown("Held:")[before..]}");
            other.Close();
            ctx.Window.Activate();
            await Task.Delay(500);
            ctx.Expect(Shown("Held:")[before..] == " 1 0 1", $"stateflow.held-keys: Shift should count again once the window is back in front:{Shown("Held:")[before..]}");
        });

        const Windows.System.VirtualKey escape = Windows.System.VirtualKey.Escape;
        await PressAsync("Within", escape, "inner 1, outer 0, cancelled 0, arrows 0", "Escape should reach the inner view only");
        await PressAsync("Within", escape, "inner 2, outer 0, cancelled 0, arrows 0", "a held Escape should count once", repeats: 3);
        await PressAsync("Inner off", escape, "inner 2, outer 1, cancelled 0, arrows 0", "Escape beside the inner view should reach the outer one");
        await ctx.InvokeButtonAsync("Inner off");
        await PressAsync("Within", escape, "inner 2, outer 2, cancelled 0, arrows 0", "Escape should go past an inner view without an action");
        await ctx.InvokeButtonAsync("Outer off");
        await PressAsync("Within", escape, "inner 2, outer 2, cancelled 1, arrows 0", "Escape should reach the shortcut once its button is enabled");

        await ctx.InvokeButtonAsync("Open sheet");
        await Task.Delay(500);
        ScrollViewer? Around() { DependencyObject? at = Named("Marks"); while (at is not null and not ScrollViewer) at = VisualTreeHelper.GetParent(at); return at as ScrollViewer; }
        await PressAsync("Marks", Windows.System.VirtualKey.Down, "inner 2, outer 2, cancelled 1, arrows 3", "a held arrow should arrive each time", repeats: 2);
        ctx.Expect(Around() is { VerticalOffset: 0, ScrollableHeight: > 0 }, $"stateflow.keys: a handled arrow should not scroll the page ({Around()?.VerticalOffset} of {Around()?.ScrollableHeight})");
        await PressAsync("Marks", escape, "inner 2, outer 2, cancelled 1, arrows 3", "Escape in a sheet should not reach what is behind it");
        await Task.Delay(500);
        ctx.Expect(Around() is null, "stateflow.keys: an Escape that is not handled should close the sheet");
    }

    /// <summary>TepFocusableDemoView: focus.views.</summary>
    private static async Task CheckFocusableAsync(HarnessContext ctx)
    {
        object? Focused() => Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        string? Shown() => ctx.Find<TextBlock>(t => t.Text.StartsWith("Focusable: ", StringComparison.Ordinal))?.Text["Focusable: ".Length..];
        async Task ExpectAsync(string expected, string why)
        {
            for (var i = 0; i < 20 && Shown() != expected; i++) await Task.Delay(50);
            ctx.Expect(Shown() == expected, $"focus.views: {why} ('{Shown()}', not '{expected}')");
        }
        // The nearest view around a text that is a stop, but not a scroll view.
        UIElement? Around(string text)
        {
            DependencyObject? at = ctx.TextBlockWith(text);
            while (at is not null and not UIElement { IsTabStop: true }) at = VisualTreeHelper.GetParent(at);
            return at is ScrollViewer ? null : at as UIElement;
        }
        UIElement? drawing() => ctx.All().OfType<FrameworkElement>().FirstOrDefault(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == "Drawing");
        Button The(string name) => ctx.All().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == name);
        var scroll = ctx.All().OfType<ScrollViewer>().First(s => s.ScrollableHeight > 0);
        var field = ctx.Find<TextBox>(_ => true)!;

        // Tab stops at each of them once, before what is in it.
        List<(string Name, Func<object?> View)> order =
        [
            ("Before", () => The("Before")), ("Card", () => Around("Card")), ("Inside", () => The("Inside")), ("Drawing", drawing),
            ("Words", () => Around("Words")), ("Total", () => Around("Total")), ("Field", () => field), ("Keys only", () => Around("Keys only")), ("Keys around", () => The("Keys around")), ("Ask", () => The("Ask")),
        ];
        foreach (var (name, view) in order) ctx.Expect(view() is UIElement { IsTabStop: true }, $"focus.views: {name} should be a stop");
        The("Before").Focus(FocusState.Keyboard);
        for (var i = 1; i < order.Count; i++)
        {
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Tab);
            ctx.Expect(ReferenceEquals(Focused(), order[i].View()), $"focus.views: Tab should go from {order[i - 1].Name} to {order[i].Name}, not to {Focused()} '{(Focused() is DependencyObject at ? VisualTreeDump.TextOf(at) : null)}'");
            if (order[i].Name == "Drawing") { await ExpectAsync("arrows 0, drawing true, group false", "the state should follow Tab"); await ctx.CaptureAsync("frame"); }
        }
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Tab, withShift: true);
        ctx.Expect(ReferenceEquals(Focused(), The("Keys around")), "focus.views: Shift+Tab should go back");
        await ExpectAsync("arrows 0, drawing false, group false", "the state should follow Tab away");

        // Its keys, before the page has them.
        Around("Card")?.Focus(FocusState.Keyboard);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Down, repeats: 1);
        await ExpectAsync("arrows 2, drawing false, group false", "the view's keys should arrive");
        ctx.Expect(scroll.VerticalOffset == 0, $"focus.views: a handled arrow shouldn't scroll the page ({scroll.VerticalOffset})");

        // From the app, and an update later.
        await ctx.InvokeButtonAsync("Ask");
        await ExpectAsync("arrows 2, drawing true, group false", "the app should give the focus");
        ctx.Expect(ReferenceEquals(Focused(), drawing()), $"focus.views: the drawing should have it, not {Focused()}");
        await ctx.InvokeButtonAsync("Turn off");
        await ExpectAsync("arrows 2, drawing false, group false", "a disabled view should lose it");
        ctx.Expect(drawing() is { IsTabStop: false } && !ReferenceEquals(Focused(), drawing()), "focus.views: a disabled view shouldn't be a stop");
        await ctx.InvokeButtonAsync("Turn off");
        ctx.Expect(drawing() is { IsTabStop: true } && !ReferenceEquals(Focused(), drawing()), "focus.views: enabled again it should be a stop, without the focus");
        await ctx.InvokeButtonAsync("Make plain");
        ctx.Expect(drawing() is { IsTabStop: false }, "focus.views: focusable(false) should end it");
        await ctx.InvokeButtonAsync("Make plain");

        // For screen readers.
        foreach (var (name, view) in new[] { ("Drawing", drawing()), ("Total", Around("Total")), ("Words", Around("Words")) })
        {
            var peer = view is null ? null : Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(view);
            ctx.Expect(peer?.IsKeyboardFocusable() == true && peer.GetName() == name, $"focus.views: a screen reader should find '{name}' ({peer?.IsKeyboardFocusable()}, '{peer?.GetName()}')");
        }

        ctx.Expect(Around("Card") is { } card && string.IsNullOrEmpty(Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(card)), "focus.views: a view around controls shouldn't be called by its first text");

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "focus.views: the harness window is not in the foreground, so the mouse was not used"); return; }
        async Task ClickAsync(FrameworkElement on)
        {
            var box = ctx.BoundsOf(on);
            await mouse.MoveAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
            await Task.Delay(150);
        }
        field.Focus(FocusState.Programmatic);
        await ClickAsync(ctx.TextBlockWith("Not this")!);
        ctx.Expect(ReferenceEquals(Focused(), field), $"focus.views: a click on a view that isn't focusable shouldn't take the focus from a field, {Focused()} has it");
        await ClickAsync(ctx.TextBlockWith("Keys only")!);
        ctx.Expect(ReferenceEquals(Focused(), field), $"focus.views: a click shouldn't give the focus to a view that is only activated, {Focused()} has it");
        await ClickAsync(ctx.TextBlockWith("Card")!);
        ctx.Expect(ReferenceEquals(Focused(), Around("Card")) && Around("Card")!.FocusState == FocusState.Pointer, $"focus.views: a click should give the focus to a focusable view, without a frame, not to {Focused()}");
        await ClickAsync(The("Inside"));
        ctx.Expect(ReferenceEquals(Focused(), The("Inside")), $"focus.views: a button in it should take its own click, not {Focused()}");
    }

    /// <summary>TepFocusablePageDemoView: focus.views, of the page as a whole.</summary>
    private static async Task CheckFocusablePageAsync(HarnessContext ctx)
    {
        object? Focused() => Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        string? Shown() => ctx.Find<TextBlock>(t => t.Text.StartsWith("Page: ", StringComparison.Ordinal))?.Text["Page: ".Length..];
        async Task ExpectAsync(string expected, string why)
        {
            for (var i = 0; i < 20 && Shown() != expected; i++) await Task.Delay(50);
            ctx.Expect(Shown() == expected, $"focus.views: {why} ('{Shown()}', not '{expected}')");
        }
        var field = ctx.Find<TextBox>(_ => true)!;
        DependencyObject? at = field;
        while (at is not null and not FrameworkElement { IsTabStop: true, UseSystemFocusVisuals: false } || ReferenceEquals(at, field)) at = VisualTreeHelper.GetParent(at);
        var page = at as FrameworkElement;
        ctx.Expect(page is not null, "focus.views: the page should be a stop, without a frame");
        await ExpectAsync("arrows 0, field true", "the field should have the first focus");
        ctx.Expect(ReferenceEquals(Focused(), field), $"focus.views: the field should have the first focus, not {Focused()}");

        // While another window is in front it stays the one with the focus, and has the cursor again afterwards.
        var other = new Window { Content = new TextBox { Text = "Another window" } };
        other.Activate();
        await Task.Delay(600);
        ctx.Expect(Shown() == "arrows 0, field true", $"focus.away: the state should stay while another window is in front ('{Shown()}')");
        other.Close();
        ctx.Window!.Activate();
        await Task.Delay(600);
        ctx.Expect(Shown() == "arrows 0, field true" && ReferenceEquals(Focused(), field), $"focus.away: the field should have the cursor again, not {Focused()} ('{Shown()}')");

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "focus.views: the harness window is not in the foreground, so the mouse was not used"); return; }
        var box = ctx.BoundsOf(ctx.TextBlockWith("Plain words")!);
        await mouse.MoveAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
        await mouse.LeftAsync(down: true);
        await mouse.LeftAsync(down: false);
        await ExpectAsync("arrows 0, field false", "a click beside the field should give the page the focus");
        ctx.Expect(ReferenceEquals(Focused(), page), $"focus.views: the page should have the focus, not {Focused()}");
        await mouse.LeftAsync(down: true);
        await mouse.LeftAsync(down: false);
        await Task.Delay(150);
        ctx.Expect(ReferenceEquals(Focused(), page), $"focus.views: the page should keep the focus at a second click, not {Focused()}");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Right);
        await ExpectAsync("arrows 1, field false", "the page's keys should arrive");
        box = ctx.BoundsOf(field);
        await mouse.MoveAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
        await mouse.LeftAsync(down: true);
        await mouse.LeftAsync(down: false);
        await ExpectAsync("arrows 1, field true", "a click on the field should give it the focus");
    }

    /// <summary>TepFocusableSplitDemoView: focus.views, of a window with a split view and a scroll view in it.</summary>
    private static async Task CheckFocusableSplitAsync(HarnessContext ctx)
    {
        object? Focused() => Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        string? Shown() => ctx.Find<TextBlock>(t => t.Text.StartsWith("Split: ", StringComparison.Ordinal))?.Text["Split: ".Length..];
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "focus.views: the harness window is not in the foreground, so the mouse was not used"); return; }
        async Task ClickAsync(FrameworkElement on)
        {
            var box = ctx.BoundsOf(on);
            await mouse.MoveAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
            await Task.Delay(200);
        }
        // First around a column that holds the split view, then of the split view itself.
        for (var arrows = 1; arrows <= 4; arrows++)
        {
            if (arrows is 1 or 3)
            {
                var field = ctx.Find<TextBox>(_ => true)!;
                await ClickAsync(field);
                ctx.Expect(ReferenceEquals(Focused(), field), $"focus.views: a click on the field should give it the focus, not {Focused()}");
            }
            await ClickAsync(ctx.TextBlockWith("Plain words")!);
            ctx.Expect(arrows <= 2 ? Focused() is Panel : Focused() is NavigationView, $"focus.views: click {arrows} on a text in a split view should give the window's view the focus, not {Focused()}");
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Right);
            await Task.Delay(200);
            ctx.Expect(Shown() == $"arrows {arrows}", $"focus.views: its keys should arrive from inside a split view ('{Shown()}', not 'arrows {arrows}')");
            if (arrows is not (2 or 4)) continue;
            await ClickAsync(ctx.All().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == "Go"));
            if (arrows == 4) ctx.Expect(Focused() is Button, $"focus.views: a button in a split view should take its own click, not {Focused()}");
            await Task.Delay(300);
        }
    }

    /// <summary>TepCancelDemoView: one Escape takes one way out, wherever the focus is.</summary>
    private static async Task CheckCancelAsync(HarnessContext ctx)
    {
        async Task PressAsync(string focused, string expected)
        {
            var button = ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains(focused) == true);
            ctx.Expect(button?.Focus(FocusState.Keyboard) == true, $"stateflow.cancel: '{focused}' should take the focus");
            await Task.Delay(200);
            await ctx.PressKeyAsync(Windows.System.VirtualKey.Escape);
            await Task.Delay(300);
            var shown = ctx.Find<TextBlock>(t => t.Text.StartsWith("Ways out: ", StringComparison.Ordinal))?.Text;
            ctx.Expect(shown == "Ways out: " + expected, $"stateflow.cancel: Escape at '{focused}' ('{shown}', not '{expected}')");
        }
        await PressAsync("Beside", "card 1, page 0");
        await PressAsync("Beside", "card 1, page 1");
        await ctx.InvokeButtonAsync("Show card");
        await PressAsync("On page", "card 2, page 1");
        await PressAsync("On page", "card 2, page 2");
        await ctx.InvokeButtonAsync("Show card");
        await ctx.InvokeButtonAsync("Lock card");
        await PressAsync("Beside", "card 2, page 3");
        await ctx.InvokeButtonAsync("No back button");
        await PressAsync("On page", "card 2, page 13");
    }

    /// <summary>commands.undo-keys: Ctrl+Z and Ctrl+Shift+Z undo and redo the typing in a focused text field, and are the menu's anywhere else.</summary>
    private static async Task CheckUndoKeysAsync(HarnessContext ctx)
    {
        var field = ctx.Find<TextBox>(_ => true);
        var elsewhere = ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains("Elsewhere") == true || ctx.BoundsOf(b).Width > 0 && b.Content is "Elsewhere");
        if (field is null || elsewhere is null)
        {
            ctx.Expect(false, $"commands.undo-keys: no field ({field is not null}) or button ({elsewhere is not null})");
            return;
        }
        string Shown() => ctx.Find<TextBlock>(t => t.Text.StartsWith("Text: ", StringComparison.Ordinal))?.Text.Replace("AB", "ab") ?? ""; // Caps Lock may be on
        field.Focus(FocusState.Keyboard);
        await Task.Delay(200);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.A);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.B);
        ctx.Expect(Shown() == "Text: ab, undone 0", $"commands.undo-keys: 'ab' should be typed ({Shown()})");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Z, withControl: true);
        await Task.Delay(200);
        ctx.Expect(Shown() == "Text: , undone 0", $"commands.undo-keys: Ctrl+Z in the field should undo the typing and nothing else ({Shown()})");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Z, withControl: true, withShift: true);
        await Task.Delay(200);
        ctx.Expect(Shown() == "Text: ab, undone 0", $"commands.undo-keys: Ctrl+Shift+Z in the field should bring the typing back and do nothing else ({Shown()})");
        elsewhere.Focus(FocusState.Keyboard);
        await Task.Delay(200);
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Z, withControl: true);
        await Task.Delay(200);
        ctx.Expect(Shown() == "Text: ab, undone 1", $"commands.undo-keys: Ctrl+Z elsewhere should be the menu's ({Shown()})");
        await ctx.PressKeyAsync(Windows.System.VirtualKey.Z, withControl: true, withShift: true);
        await Task.Delay(200);
        ctx.Expect(Shown() == "Text: ab, undone 11", $"commands.undo-keys: Ctrl+Shift+Z elsewhere should be the menu's ({Shown()})");

        // commands.changed-menu: each key runs its item once, however often the menu has changed. A step changes it.
        async Task PressAsync(Windows.System.VirtualKey key, int undone, string what)
        {
            await ctx.PressKeyAsync(key, withControl: true);
            await Task.Delay(200);
            ctx.Expect(Shown() == $"Text: ab, undone {undone}", $"commands.changed-menu: {what} ({Shown()}, not {undone})");
        }
        await PressAsync(Windows.System.VirtualKey.Z, 12, "a key should run its item once");
        await PressAsync(Windows.System.VirtualKey.Z, 13, "a key should run its item once, after more changes");
        await PressAsync(Windows.System.VirtualKey.L, 113, "a submenu's key should run its item once");
        await PressAsync(Windows.System.VirtualKey.J, 113, "the key of an item that is off should do nothing");
        await PressAsync(Windows.System.VirtualKey.K, 113, "the key of an item that is gone should do nothing");

        var edit = ctx.Find<MenuBarItem>(m => m.Title == "Edit");
        var opener = edit is null ? null : Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(edit)
            ?.GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.ExpandCollapse) as Microsoft.UI.Xaml.Automation.Provider.IExpandCollapseProvider;
        if (opener is null) { ctx.Expect(false, "commands.changed-menu: no Edit menu to open"); return; }
        opener.Expand();
        await Task.Delay(500);
        // Text typed by a program changes nothing in the menu, so the steps are its items' own.
        foreach (var undone in new[] { 114, 115 })
        {
            if (edit!.Items.OfType<MenuFlyoutItem>().FirstOrDefault(i => i.Text.StartsWith("Undo Step", StringComparison.Ordinal)) is { } step
                && Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer.CreatePeerForElement(step)
                    ?.GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.Invoke) is Microsoft.UI.Xaml.Automation.Provider.IInvokeProvider invoker) invoker.Invoke();
            await Task.Delay(300);
            ctx.Expect(Shown() == $"Text: ab, undone {undone}", $"commands.changed-menu: the menu's item should run ({Shown()}, not {undone})");
        }
        opener.Collapse();
        await Task.Delay(300);
        elsewhere.Focus(FocusState.Keyboard);
        await Task.Delay(200);
        await PressAsync(Windows.System.VirtualKey.Z, 116, "a key should run its item once, after a change while the menu was open");
    }

    private static async Task CheckCanvasAsync(HarnessContext ctx)
    {
        var canvas = ctx.TepElements().OfType<Canvas>().FirstOrDefault(c => c.ActualWidth == 120 && c.ActualHeight == 80);
        if (canvas is null) { ctx.Expect(false, "drawing.canvas-pictures: no canvas"); return; }
        var colors = new Dictionary<string, string>();
        for (var attempt = 0; attempt < 20; attempt++) // the picture is decoded in the background
        {
            var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await bitmap.RenderAsync(canvas);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
            string At(int x, int y)
            {
                var i = (y * bitmap.PixelHeight / 80 * bitmap.PixelWidth + x * bitmap.PixelWidth / 120) * 4;
                return i + 3 >= pixels.Length || pixels[i + 3] < 128 ? "none"
                    : pixels[i + 1] > 150 ? "green" : pixels[i + 2] > 170 ? "red" : pixels[i] > 170 ? "blue" : "mixed";
            }
            colors = new()
            {
                ["picture"] = At(10, 10), ["inside clip"] = At(35, 10), ["outside clip"] = At(45, 10), ["moved"] = At(75, 15),
                ["after move"] = At(100, 10), ["gradient start"] = At(3, 40), ["gradient middle"] = At(20, 40), ["gradient end"] = At(37, 40),
            };
            if (colors["picture"] == "green") break;
            await Task.Delay(100);
        }
        void Drawn(string rule, string part, string color) =>
            ctx.Expect(colors[part] == color, $"{rule}: {part} should be {color}, not {colors[part]}");
        Drawn("drawing.canvas-pictures", "picture", "green");
        Drawn("drawing.canvas-layers", "inside clip", "red");
        Drawn("drawing.canvas-layers", "outside clip", "none");
        Drawn("drawing.canvas-layers", "moved", "red");
        Drawn("drawing.canvas-layers", "after move", "none");
        Drawn("drawing.canvas-gradient", "gradient start", "red");
        Drawn("drawing.canvas-gradient", "gradient middle", "mixed");
        Drawn("drawing.canvas-gradient", "gradient end", "blue");

        var text = ctx.Find<TextBlock>(t => t.Text == "Corner");
        var corner = text?.TransformToVisual(canvas).TransformPoint(new Windows.Foundation.Point(text.ActualWidth, text.ActualHeight));
        ctx.Expect(corner is { } c && Math.Abs(c.X - 120) <= 1 && Math.Abs(c.Y - 70) <= 1, $"drawing.canvas-text: its corner should be at 120,70, not {corner}");
        ctx.Expect(text is { FontWeight.Weight: >= 600, Foreground: SolidColorBrush { Color: { R: 255, G: 0, B: 0 } } }, "drawing.canvas-text: it should be bold and red");

        // drawing.canvas-measure: a text is as large as the app was told while it drew.
        var fitted = ctx.Find<TextBlock>(t => TextOf(t) == "Will all of it fit");
        var said = ctx.Find<TextBlock>(t => t.Text.Split(' ') is { Length: 2 } two && two.All(part => double.TryParse(part, System.Globalization.CultureInfo.InvariantCulture, out _)))?.Text
            .Split(' ').Select(part => double.Parse(part, System.Globalization.CultureInfo.InvariantCulture)).ToArray();
        var measured = fitted is null ? null : TepCanvasText.LayoutOf(fitted);
        ctx.Expect(said is not null && measured is { Lines.Count: 2 } && Math.Abs(measured.Width - said[0]) < 0.6 && Math.Abs(measured.Height - said[1]) < 0.6,
            $"drawing.canvas-measure: two lines of {(said is null ? "nothing" : string.Join("x", said))}, not {measured?.Lines.Count} of {measured?.Width:0.##}x{measured?.Height:0.##}");

        // drawing.canvas-styles: a text with several styles, its corner at the anchor.
        var styled = ctx.Find<TextBlock>(t => TextOf(t) == "a Big");
        var big = styled?.Inlines.OfType<Microsoft.UI.Xaml.Documents.Run>().Last();
        ctx.Expect(big is { FontSize: 24, FontStyle: Windows.UI.Text.FontStyle.Italic, TextDecorations: Windows.UI.Text.TextDecorations.Underline, Foreground: SolidColorBrush { Color: { R: 255, G: 0, B: 0 } } },
            $"drawing.canvas-styles: 'Big' should be large, italic, underlined and red ({big?.FontSize} {big?.FontStyle} {big?.TextDecorations})");
        var end = styled?.TransformToVisual((UIElement)styled.Parent).TransformPoint(new Windows.Foundation.Point(styled.ActualWidth, styled.ActualHeight));
        ctx.Expect(end is { } e && Math.Abs(e.X - 200) <= 1 && Math.Abs(e.Y - 80) <= 1, $"drawing.canvas-styles: its corner should be at 200,80, not {end}");

        // text.renderer: each letter as far along as the ones before it are wide.
        var letters = "Wimple".Select(c => ctx.Find<TextBlock>(t => t.Text == c.ToString())).ToList();
        if (letters.Contains(null))
        {
            ctx.Expect(false, $"text.renderer: letters missing ({string.Join("", letters.Select(l => l?.Text ?? "?"))})");
        }
        else
        {
            var starts = letters.Select(l => ctx.BoundsOf(l!).Left - ctx.BoundsOf(letters[0]!).Left).ToList();
            var expected = Enumerable.Range(0, 6).Select(i =>
            {
                var start = new TextBlock { Text = "Wimple"[..i], FontSize = 20, UseLayoutRounding = false };
                start.Measure(new Windows.Foundation.Size(1000, 1000));
                start.Arrange(new Windows.Foundation.Rect(0, 0, 1000, 1000));
                return i == 0 ? 0 : start.ActualWidth;
            }).ToList();
            ctx.Expect(starts.Zip(expected).All(p => Math.Abs(p.First - p.Second) < 1),
                $"text.renderer: letters should be at {string.Join(" ", expected.Select(x => x.ToString("0.#")))}, not {string.Join(" ", starts.Select(x => x.ToString("0.#")))}");
        }
        static string TextOf(TextBlock t) => t.Inlines.Count > 0 ? string.Concat(t.Inlines.OfType<Microsoft.UI.Xaml.Documents.Run>().Select(r => r.Text)) : t.Text;

        // drawing.canvas-dash: an odd list of lengths repeats, so the dashes become gaps.
        var dashes = ctx.TepElements().OfType<Microsoft.UI.Xaml.Shapes.Path>().Where(p => p.StrokeDashArray?.Count > 0)
            .Select(p => string.Join(" ", p.StrokeDashArray.Select(d => d * p.StrokeThickness))).ToList();
        ctx.Expect(dashes.SequenceEqual(new[] { "5 5", "6 2 1 6 2 1" }), $"drawing.canvas-dash: got {string.Join(", ", dashes)}");

        // drawing.canvas-theme: what follows the theme is drawn again in its new colors.
        bool IsLight() => ctx.Find<TextBlock>(t => t.Text == "Theme")?.Foreground is SolidColorBrush { Color.R: > 128 };
        var root = (FrameworkElement)VisualTreeHelper.GetParent(ctx.Root);
        var dark = ctx.Root.ActualTheme == ElementTheme.Dark;
        ctx.Expect(IsLight() == dark, "drawing.canvas-theme: the text should contrast with the window");
        root.RequestedTheme = dark ? ElementTheme.Light : ElementTheme.Dark;
        await Task.Delay(500);
        ctx.Expect(IsLight() != dark, "drawing.canvas-theme: the text should follow the new theme");
        root.ClearValue(FrameworkElement.RequestedThemeProperty);
        await Task.Delay(300);

        // stacks.divider: upright in a row, however its siblings share the width, and flat below one.
        Windows.Foundation.Rect Box(FrameworkElement e) =>
            e.TransformToVisual(null).TransformBounds(new Windows.Foundation.Rect(0, 0, e.ActualWidth, e.ActualHeight));
        bool IsLine(double length) => length is > 0.5 and < 2; // rounded to whole pixels of a scaled display
        var one = Box(ctx.Find<TextBlock>(t => t.Text == "One")!);
        var two = Box(ctx.Find<TextBlock>(t => t.Text == "Two")!);
        var lines = ctx.TepElements().OfType<Border>().Select(Box).Where(b => IsLine(b.Width) || IsLine(b.Height)).ToList();
        ctx.Expect(lines.Count == 3 && IsLine(lines[0].Width) && Math.Abs(lines[0].Height - 20) < 1 && IsLine(lines[1].Width) && Math.Abs(lines[1].Height - 40) < 1 && lines[2].Width > 100,
            $"stacks.divider: expected 1x20, 1x40 and a flat one, got {string.Join("; ", lines.Select(l => $"{l.Width:F0}x{l.Height:F0}"))}");
        ctx.Expect(Math.Abs(two.Left - one.Right - 17) <= 1, $"stacks.divider: 17 between the texts, not {two.Left - one.Right:F0}");
    }

    /// <summary>TepAspectRatioDemoView: views without a size of their own, held to a ratio.</summary>
    private static Task CheckAspectRatioAsync(HarnessContext ctx)
    {
        Windows.Foundation.Rect Box(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
        void Sized(string rule, string id, double width, double height)
        {
            var box = Box(id);
            ctx.Expect(Math.Abs(box.Width - width) <= 1.5 && Math.Abs(box.Height - height) <= 1.5,
                $"layout.aspect-ratio.{rule}: '{id}' should be {width}x{height}, not {box.Width:F0}x{box.Height:F0}");
        }

        Sized("spacer", "reader over spacer", 120, 120);
        var below = ctx.BoundsOfText("Below") ?? default;
        ctx.Expect(Math.Abs(below.Top - Box("reader over spacer").Bottom) <= 1.5, "layout.aspect-ratio.spacer: the text should follow the view directly");
        Sized("spacer", "nested", 120, 120);
        Sized("spacer", "canvas beside spacer", 120, 60);
        Sized("spacer", "reader beside spacer", 120, 60);
        Sized("share", "beside color", 100, 100);
        Sized("share", "color", 120, 100);
        Sized("frame", "in frame", 60, 60);
        // 60 + 8 + 200 + 8 + 200 + 8 points from the row's start to the frame, and 30 to its middle.
        var row = Box("canvas beside spacer").Left;
        ctx.Expect(Math.Abs(Box("in frame").Left - row - 446) <= 2, $"layout.aspect-ratio.frame: it should be centered in its frame, not at {Box("in frame").Left - row:F0}");
        Sized("frame", "capped", 100, 50);
        Sized("frame", "padded", 100, 100);
        Sized("frame", "fill", 120, 60);
        Sized("scroll", "unlimited height", 120, 60);
        Sized("scroll", "unlimited width", 80, 40);
        return Task.CompletedTask;
    }

    /// <summary>TepPositionsDemoView: geometry.position.*.</summary>
    private static async Task CheckPositionsAsync(HarnessContext ctx)
    {
        void ReaderIsRight(string when)
        {
            var text = ctx.Find<TextBlock>(t => t.Text.StartsWith("card "));
            var place = text?.TransformToVisual(null).TransformPoint(default) ?? default;
            var expected = $"card 15,25 window {Math.Round(place.X)},{Math.Round(place.Y)}";
            ctx.Expect(text?.Text == expected, $"geometry.position.reader: {when}, the reader should say '{expected}', not '{text?.Text}'");
        }

        await Task.Delay(500);
        ReaderIsRight("at first");

        var first = ctx.BoundsOfText("first value") ?? default;
        var second = ctx.BoundsOfText("second value") ?? default;
        ctx.Expect(first.Width > 0 && Math.Abs(first.Left - second.Left) <= 1, $"geometry.position.guide: a guide inside a row should line the rows up ({first.Left:F1} and {second.Left:F1})");
        ctx.Expect((ctx.BoundsOfText("Name") ?? default).Left > (ctx.BoundsOfText("A longer name") ?? default).Left + 10, "geometry.position.guide: the shorter row should be the one that moved");

        var third = ctx.BoundsOfText("third value") ?? default;
        var fourth = ctx.BoundsOfText("fourth value") ?? default;
        ctx.Expect(third.Width > 0 && Math.Abs(third.Left - fourth.Left) <= 1, $"geometry.position.guide: a VStackLayout should line its rows up ({third.Left:F1} and {fourth.Left:F1})");

        Windows.Foundation.Rect Named(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
        var marked = ctx.BoundsOfText("marked") ?? default;
        var mark = Named("mark");
        ctx.Expect(mark.Width > 0 && Math.Abs(mark.Left - marked.Left) <= 1 && Math.Abs(mark.Bottom - marked.Bottom) <= 1.5,
            $"geometry.position.guide: an overlay should start at the guide, at the bottom ({mark} at {marked})");
        var behind = Named("behind");
        ctx.Expect(behind.Width > 0 && Math.Abs(behind.Right - marked.Left) <= 1 && Math.Abs(behind.Top - marked.Top) <= 1.5,
            $"geometry.position.guide: a background should end at the guide, at the top ({behind} at {marked})");
        var before = Named("before");
        var plain = ctx.BoundsOfText("plain") ?? default;
        ctx.Expect(before.Width > 0 && Math.Abs(before.Right - plain.Left) <= 1, $"geometry.position.guide: a background should be able to lie before its view ({before} at {plain})");
        var frame = Named("frame");
        var framed = ctx.BoundsOfText("framed") ?? default;
        ctx.Expect(Math.Abs(frame.Width - 200) <= 1 && Math.Abs(framed.Left - frame.Left - 30) <= 1 && Math.Abs(framed.Bottom - frame.Bottom) <= 1.5,
            $"geometry.position.guide: a frame should place its text by the guide ({framed} in {frame})");

        void IsCentered(string when, string what, Windows.Foundation.Rect box, double x, double y)
        {
            var space = Named("space");
            var (left, top) = (box.Left + box.Width / 2 - space.Left, box.Top + box.Height / 2 - space.Top);
            ctx.Expect(box.Width > 0 && Math.Abs(left - x) <= 1.5 && Math.Abs(top - y) <= 1.5,
                $"geometry.position.placed: {when}, the {what} should be centered on {x:F0},{y:F0}, not {left:F1},{top:F1}");
        }
        void AllPlaced(string when)
        {
            IsCentered(when, "button", Named("counter"), 80, 30);
            IsCentered(when, "view with an offset", Named("shifted"), 205, 37);
            IsCentered(when, "text", ctx.BoundsOfText("measured") ?? default, 260, 30);
            IsCentered(when, "text with a background and a shadow", ctx.BoundsOfText("card") ?? default, 290, 46);
        }
        AllPlaced("at first");
        await ctx.InvokeButtonAsync("Count 0");
        await Task.Delay(300);
        ctx.Expect(ctx.TextBlockWith("Count 1") is not null, "geometry.position.placed: the button should have counted");
        AllPlaced("once the button changed");
        IsCentered("at first", "growing button", Named("grower"), 150, 30);
        for (var step = 0; step < 2; step++)
        {
            await ctx.InvokeButtonAsync($"G{step}");
            await Task.Delay(400);
            ctx.Expect(ctx.TextBlockWith($"G{step + 1}") is not null, $"geometry.position.placed: the growing button should have got to step {step + 1}");
            IsCentered(step == 0 ? "once it grew" : "once it had no fixed size", "growing button", Named("grower"), 150, 30);
        }
        AllPlaced("once the button beside them grew");

        for (var step = 0; step < 3; step++)
        {
            var (space, moved) = (Named("shift space"), Named("shifted grower"));
            // The button keeps its size, in the middle of a frame that grows.
            var (x, y) = (space.Left - 6 - (50 + 30 * step) / 2.0, space.Top + 6 + (34 + 10 * step) / 2.0);
            ctx.Expect(Math.Abs(moved.Left + moved.Width / 2 - x) <= 1 && Math.Abs(moved.Top + moved.Height / 2 - y) <= 1,
                $"geometry.position.shift: in step {step} the view should end, with its padding, where its place begins ({moved} beside {space})");
            await ctx.InvokeButtonAsync($"S{step}");
            await Task.Delay(300);
        }

        ctx.Expect(ctx.TextBlockWith("Scrolled 0") is not null, "geometry.position.scroll: nothing is scrolled at first");
        ctx.Find<ScrollViewer>(v => v.ScrollableHeight > 100)?.ChangeView(null, 120, null, true);
        await Task.Delay(500);
        ctx.Expect(ctx.TextBlockWith("Scrolled 120") is not null, $"geometry.position.scroll: the view should follow the scrolling ({ctx.Find<TextBlock>(t => t.Text.StartsWith("Scrolled"))?.Text})");
        await ctx.CaptureAsync("positions");

        await ctx.InvokeButtonAsync("Lower");
        await Task.Delay(500);
        ReaderIsRight("once it moved without a new size");
    }

    /// <summary>TepOverlaySizesDemoView: layout.overlay.*.</summary>
    private static async Task CheckOverlaySizesAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("overlays");
        Windows.Foundation.Rect Box(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
        void At(string rule, string what, Windows.Foundation.Rect box, double left, double top, double width, double height) =>
            ctx.Expect(Math.Abs(box.Left - left) <= 1.5 && Math.Abs(box.Top - top) <= 1.5 && Math.Abs(box.Width - width) <= 1.5 && Math.Abs(box.Height - height) <= 1.5,
                $"layout.overlay.{rule}: {what} should be {width:F0}x{height:F0} at {left:F0},{top:F0}, not {box.Width:F0}x{box.Height:F0} at {box.Left:F0},{box.Top:F0}");

        void MeterFits(string when, double side)
        {
            var square = Box("square");
            var (below, label, meter) = (ctx.BoundsOfText("Bottom") ?? default, ctx.BoundsOfText("M") ?? default, Box("meter"));
            At("fits", $"the {when} square", square, square.Left, square.Top, side, side);
            At("fits", $"what is in the {when} square", Box("inside"), square.Left, square.Top, side, side);
            At("fits", $"the {when} square's drawing", Box("drawing"), square.Left, square.Top, side, side);
            ctx.Expect(Math.Abs(below.Top - square.Bottom) <= 1.5, $"layout.overlay.fits: the text should follow the {when} square directly ({below.Top:F0} after {square.Bottom:F0})");
            ctx.Expect(Math.Abs(label.Top - square.Top) <= 1.5, $"layout.overlay.fits: the meter's label should be at the {when} square's top ({label.Top:F0}, not {square.Top:F0})");
            At("fits", $"the {when} square's meter", meter, square.Left - 30, label.Bottom + 2, 20, square.Bottom - label.Bottom - 2);
            At("fits", $"the {when} square's level", Box("level"), meter.Left, meter.Top + meter.Height / 4, 20, meter.Height * 3 / 4);
        }
        MeterFits("wide", 120);
        var low = Box("low square");
        At("fits", "the low square", low, low.Left, low.Top, 80, 80);
        At("fits", "its background", Box("back"), low.Left - 5, low.Top - 5, 90, 90);

        var small = Box("small");
        At("larger", "the small view", small, small.Left, small.Top, 40, 20);
        At("larger", "the large overlay", Box("large"), small.Left - 10, small.Top - 20, 60, 60);
        var corner = Box("cornered");
        At("larger", "the second small view", corner, small.Left + 80, small.Top, 40, 20);
        At("larger", "the overlay from its corner", Box("large corner"), corner.Right - 60, corner.Top, 60, 60);
        ctx.Expect(Math.Abs(Box("row end").Left - small.Left - 240) <= 1.5, $"layout.overlay.larger: overlays should not move the row ({Box("row end").Left - small.Left:F0})");
        At("larger", "the wide row", Box("wide row"), small.Left + 160 + 40 - 70, small.Top + 30, 70, 10);

        var text = ctx.BoundsOfText("Several words here") ?? default;
        ctx.Expect(text.Width <= 81 && text.Height > 25, $"layout.overlay.text: it should wrap at the view's width ({text.Width:F0}x{text.Height:F0})");
        var before = ctx.BoundsOfText("Behind this") ?? default;
        At("text", "what is behind the text", Box("behind"), before.Left, before.Top, before.Width, before.Height);
        // The card's background has the padding in it.
        FrameworkElement? card = ctx.TextBlockWith("Behind this");
        while (card is not null && card is not Border { Background: SolidColorBrush }) card = VisualTreeHelper.GetParent(card) as FrameworkElement;
        At("text", "the card around both", card is null ? default : ctx.BoundsOf(card), before.Left - 10, before.Top - 10, before.Width + 20, before.Height + 20);
        var greedy = Box("greedy");
        ctx.Expect(greedy.Width > 150, $"layout.overlay.greedy: the view should fill its row ({greedy.Width:F0})");
        At("greedy", "what is over a view that fills", Box("over greedy"), greedy.Left, greedy.Top, greedy.Width, 30);

        // Smaller, larger and smaller again: nothing keeps an earlier size.
        foreach (var (when, side) in new[] { ("narrow", 60.0), ("widened", 120.0), ("narrowed", 60.0) })
        {
            await ctx.InvokeButtonAsync("Top");
            await Task.Delay(500);
            MeterFits(when, side);
            await ctx.CaptureAsync(when);
        }

        // Nothing is cut off: the corners of what reaches past its view are drawn.
        var frame = ((TepWinUIWindow)ctx.Window).RootHost;
        var origin = ctx.Root.TransformToVisual(frame).TransformPoint(default);
        var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
        await bitmap.RenderAsync(frame);
        var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
        var scale = bitmap.PixelWidth / frame.ActualWidth;
        bool IsColored(double x, double y)
        {
            var i = ((int)((origin.Y + y) * scale) * bitmap.PixelWidth + (int)((origin.X + x) * scale)) * 4;
            return i >= 0 && i + 3 < pixels.Length && pixels[i + 3] > 128 && pixels[i + 1] > pixels[i + 2] + 60; // green, not red
        }
        foreach (var id in new[] { "large", "large corner" })
        {
            var box = Box(id);
            ctx.Expect(IsColored(box.Left + 3, box.Top + 3) && IsColored(box.Right - 3, box.Bottom - 3) && IsColored(box.Left + 3, box.Bottom - 3),
                $"layout.overlay.larger: '{id}' should be drawn whole");
        }
        ctx.Expect(IsColored(Box("wide row").Left + 3, Box("wide row").Top + 5), "layout.overlay.larger: the wide row should be drawn whole");
    }

    /// <summary>TepCanvasLayersDemoView: the numbers of the first eleven were read from Apple's canvas.</summary>
    private static async Task CheckCanvasLayersAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        Windows.Foundation.Rect Box(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
        var origin = ctx.Root.TransformToVisual(null).TransformPoint(default);
        var scale = ctx.Root.XamlRoot.RasterizationScale;
        var picture = WindowPicture.Of(ctx.Window);
        void Is(string id, double x, double y, int expected, int tolerance = 6)
        {
            var box = Box(id);
            var color = picture.At((origin.X + box.Left + x) * scale, (origin.Y + box.Top + y) * scale);
            var isNear = new[] { 16, 8, 0 }.All(shift => Math.Abs((color >> shift & 255) - (expected >> shift & 255)) <= tolerance);
            ctx.Expect(isNear, $"canvas.layers: '{id}' should be {expected:X6} at {x},{y}, not {color:X6}");
        }
        Is("blur", 40.5, 50, 0x2929FF);
        Is("blur", 45.5, 50, 0x5252FF);
        Is("blur", 60.5, 50, 0xDEDEFF);
        Is("blur", 90, 50, 0xFFFFFF);
        Is("shadow", 50, 50, 0x0000FF);
        Is("shadow", 75, 75, 0xFF0000);
        Is("shadow", 25, 25, 0xFFFFFF);
        Is("above", 50, 50, 0xFF0000);
        Is("above", 35, 35, 0x0000FF);
        Is("around", 25, 25, 0xFF0000);
        Is("around", 50, 50, 0x0000FF);
        Is("around", 75, 75, 0xFFFFFF);
        Is("threshold", 45, 50, 0xFF0000);
        Is("threshold", 55, 50, 0xFFFFFF);
        Is("contrast", 50, 50, 0x80FFFF);
        Is("multiply", 40, 50, 0x808000);
        Is("multiply", 60, 50, 0x8080FF);
        Is("multiply", 10, 50, 0xFFFF00);
        Is("layer", 40, 50, 0xFF8080);
        Is("layer", 10, 50, 0x8080FF);
        Is("mask", 40, 50, 0x8080FF);
        Is("mask", 10, 50, 0xFFFFFF);
        Is("mask", 60, 50, 0xFFFFFF);
        Is("inverse", 50, 50, 0xFFFFFF);
        Is("inverse", 32, 32, 0x0000FF);
        Is("turned", 50, 50, 0x0000FF);
        Is("turned", 50, 75, 0xFF0000);
        Is("turned", 75, 50, 0xFFFFFF);
        // The shadow of a shape's style reaches out of the shape's frame.
        var shape = Box("shape");
        Is("shape", shape.Width / 2, 20, 0x0000FF);
        Is("shape", shape.Width / 2 + 28, 20, 0xFF0000);
        Is("shape", shape.Width / 2 + 42, 20, 0xFFFFFF);
        // Nothing is drawn outside of a canvas.
        var gap = picture.At((origin.X + Box("blur").Left - 4) * scale, (origin.Y + Box("blur").Top + 50) * scale);
        ctx.Expect(gap == picture.At((origin.X + Box("blur").Left - 9) * scale, (origin.Y + Box("blur").Top + 50) * scale),
            $"canvas.layers: the blur should end where the canvas does ({gap:X6} beside it)");
        // Made up of the rules for these.
        Is("both", 10, 50, 0xFFFF00);
        Is("both", 40, 50, 0x800000);
        Is("both", 47.5, 50, 0x808000);
        Is("both", 60, 50, 0x8080FF);
        Is("both", 32, 32, 0xFFFF00);
        Is("both", 68, 68, 0xFFFFFF);
        Is("both", 90, 90, 0x0000FF);
        Is("moved", 30, 30, 0x0000FF);
        Is("moved", 50, 30, 0xFF0000);
        Is("moved", 70, 30, 0xFFFFFF);
        Is("moved", 30, 90, 0x0000FF);
        Is("edge", 20, 50, 0xFF0000);
        Is("edge", 60, 50, 0xFFFFFF);
        Is("exclusive", 10, 50, 0x0000FF);
        Is("exclusive", 40, 50, 0xFFFFFF);
        Is("exclusive", 60, 50, 0xFF0000);
        foreach (var width in new[] { 200, 60 })
        {
            await ctx.InvokeButtonAsync("Size");
            await Task.Delay(500);
            picture = WindowPicture.Of(ctx.Window);
            Is("resized", width - 6, 20, 0x0000FF);
        }
        await CheckLayersAreSharpAsync(ctx);
        await CheckCanvasShapesAsync(ctx);
    }

    /// <summary>
    /// Each kind of element of a path, alone in a field of 50 by 50, and a clip to a rounded rectangle, which needs no
    /// picture of its own: a canvas that is resized is drawn anew at each step.
    /// </summary>
    private static async Task CheckCanvasShapesAsync(HarnessContext ctx)
    {
        static string At(string name, double x, double y) =>
            FormattableString.Invariant($$"""
            "{{name}}": { "x": {{x}}, "y": {{y}} }
            """);
        static string Box(string kind, double x, double y, double width, double height, string more = "") =>
            $$"""{ "{{kind}}": { "_0": { {{At("origin", x, y)}}, "size": { "width": {{width}}, "height": {{height}} } }{{more}} } }""";
        static string Fill(string path) =>
            $$"""{ "fill": { "color": { "semantic": "custom", "red": 1, "green": 0, "blue": 0, "opacity": 1 }, "path": [ {{path}} ] } }""";
        static string Move(double x, double y) => $$"""{ "move": { {{At("to", x, y)}} } }""";
        static string Line(double x, double y) => $$"""{ "line": { {{At("to", x, y)}} } }""";
        const string close = """{ "closeSubpath": {} }""";
        // Where each is red and where it isn't, from the field's corner.
        (string Name, string Path, (int X, int Y)[] Red, (int X, int Y)[] White)[] shapes =
        [
            ("rect", Box("rect", 10, 10, 30, 30), [(12, 12), (38, 38)], [(8, 25), (42, 25)]),
            ("roundedRect", Box("roundedRect", 60, 10, 30, 30, ", \"cornerRadius\": 12"), [(25, 12), (12, 25), (38, 25), (25, 38)], [(11, 11), (39, 11), (11, 39), (39, 39)]),
            ("ellipse", Box("ellipse", 110, 15, 30, 20), [(12, 25), (38, 25), (25, 17), (25, 33)], [(12, 17), (38, 33)]),
            ("arc", $$"""{ "arc": { {{At("center", 175, 25)}}, "radius": 15, "startAngleRadians": 0, "endAngleRadians": 3.14159265, "clockwise": true } }""",
                [(25, 28), (25, 38), (13, 27)], [(25, 22), (25, 12)]),
            ("circle", $$"""{ "arc": { {{At("center", 225, 25)}}, "radius": 15, "startAngleRadians": 0, "endAngleRadians": 6.28318531, "clockwise": true } }""",
                [(25, 12), (25, 38), (12, 25), (38, 25)], [(13, 13), (37, 37)]),
            ("curves", $$"""{{Move(10, 85)}}, { "quadCurve": { {{At("control", 25, 45)}}, {{At("to", 40, 85)}} } }, {{close}}""", [(25, 33), (25, 20)], [(25, 13), (12, 20)]),
            ("cubic", $$"""{{Move(60, 85)}}, { "curve": { {{At("control1", 60, 55)}}, {{At("control2", 90, 55)}}, {{At("to", 90, 85)}} } }""", [(25, 33), (25, 16)], [(25, 10), (12, 14)]),
            // What follows a closed figure starts where that did.
            ("closed", $$"""{{Move(110, 60)}}, {{Line(125, 60)}}, {{Line(110, 75)}}, {{close}}, {{Line(110, 90)}}, {{Line(140, 90)}}""", [(12, 12), (15, 35), (14, 24)], [(35, 15), (38, 12)]),
        ];
        var holes = $$"""
            { "paint": { "path": [ {{Box("rect", 160, 60, 30, 30)}}, {{Box("rect", 170, 70, 10, 10)}} ], "eoFill": true,
                "paint": { "kind": "linear", {{At("start", 160, 60)}}, {{At("end", 190, 60)}}, "stops": [ { "location": 0 }, { "location": 1 } ] } } }
            """;
        var clip = $$"""
            { "save": {} }, { "translate": { "x": 200, "y": 50 } }, { "clipPath": { "path": [ {{Box("roundedRect", 10, 10, 30, 30, ", \"cornerRadius\": 12")}} ] } },
            {{Fill(Box("rect", 0, 0, 50, 50))}}, { "restore": {} }
            """;
        var commands = string.Join(", ", [.. shapes.Select(s => Fill(s.Path)), holes, clip]);
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Shapes", store, new SentMessages());
        store.ApplyMutationBatchJson($$"""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "canvas", "width": 260, "height": 110,
                    "canvasColors": [ "#FFFFFFFF", {{string.Join(", ", Enumerable.Repeat("\"#FFFF0000\"", shapes.Length + 3))}} ],
                    "canvasCommands": [ {{Fill(Box("rect", 0, 0, 260, 110))}}, {{commands}} ] } },
                { "op": "setRoot", "handle": 1 }] }
            """);
        window.Activate();
        await Task.Delay(800);
        DependencyObject top = window.Content;
        while (VisualTreeHelper.GetParent(top) is { } above) top = above;
        var canvas = VisualTreeDump.Walk(top).OfType<Canvas>().First(c => c.ActualWidth == 260);
        var scale = canvas.XamlRoot.RasterizationScale;
        var place = canvas.TransformToVisual(null).TransformPoint(default);
        var picture = WindowPicture.Of(window);
        void Is(string name, int field, (int X, int Y) at, int expected)
        {
            var color = picture.At((place.X + field % 5 * 50 + at.X + 0.5) * scale, (place.Y + field / 5 * 50 + at.Y + 0.5) * scale);
            ctx.Expect(color == expected, $"canvas.shapes: '{name}' should be {expected:X6} at {at.X},{at.Y}, not {color:X6}");
        }
        for (var i = 0; i < shapes.Length; i++)
        {
            foreach (var at in shapes[i].Red) Is(shapes[i].Name, i, at, 0xFF0000);
            foreach (var at in shapes[i].White) Is(shapes[i].Name, i, at, 0xFFFFFF);
        }
        Is("holes", 8, (12, 25), 0xFF0000);
        Is("holes", 8, (25, 25), 0xFFFFFF);
        foreach (var at in new[] { (25, 12), (12, 25), (38, 25), (25, 38) }) Is("rounded clip", 9, at, 0xFF0000);
        foreach (var at in new[] { (12, 12), (38, 12), (12, 38), (38, 38), (5, 25) }) Is("rounded clip", 9, at, 0xFFFFFF);
        var paths = VisualTreeDump.Walk(canvas).OfType<Microsoft.UI.Xaml.Shapes.Path>().Count();
        ctx.Expect(paths == shapes.Length + 3, $"canvas.shapes: a clip to a rounded rectangle should need no mask, but there are {paths} paths for {shapes.Length + 3} fills");
        window.Close();
    }

    /// <summary>An edge on a whole pixel stays on it in a layer, however far its effects reach. At a scale of 100 % it always does.</summary>
    private static async Task CheckLayersAreSharpAsync(HarnessContext ctx)
    {
        static string Fill(int x, int y, int width, int height) =>
            $$"""{ "fill": { "color": { "semantic": "custom", "red": 1, "green": 0, "blue": 0, "opacity": 1 }, "path": [ { "rect": { "_0": { "origin": { "x": {{x}}, "y": {{y}} }, "size": { "width": {{width}}, "height": {{height}} } } } } ] } }""";
        const string layer = """{ "layer": { "_0": { "effects": [ { "shadow": { "_0": { "radius": 1.5, "x": 0, "y": 0, "color": { "semantic": "custom", "red": 1, "green": 1, "blue": 1, "opacity": 1 }, "isAbove": false, "isAlone": false, "isInverse": false } } } ] } } }""";
        foreach (var layers in new[] { 1, 2, 3 })
        {
            var store = new TepWinUIStore();
            var window = new TepWinUIWindow("Sharp", store, new SentMessages());
            // A white shadow on white, so that only the red is seen. The rows of layers are 40 apart.
            var commands = string.Join(", ", Enumerable.Range(0, layers).Select(i => $"{layer}, {Fill(20, 20 + 40 * i, 40, 20)}, {{ \"endLayer\": {{}} }}"));
            var colors = string.Join(", ", Enumerable.Repeat("\"#FFFFFFFF\", \"#FFFF0000\"", layers));
            store.ApplyMutationBatchJson($$"""
                { "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 1, "widget": { "kind": "canvas", "width": 200, "height": 200, "canvasColors": [ "#FFFFFFFF", {{colors}} ],
                        "canvasCommands": [ {{Fill(0, 0, 200, 200)}}, {{commands}} ] } },
                    { "op": "setRoot", "handle": 1 }] }
                """);
            window.Activate();
            await Task.Delay(800);
            DependencyObject top = window.Content;
            while (VisualTreeHelper.GetParent(top) is { } above) top = above;
            var canvas = VisualTreeDump.Walk(top).OfType<Canvas>().First(c => c.ActualWidth == 200);
            var scale = canvas.XamlRoot.RasterizationScale;
            var place = canvas.TransformToVisual(null).TransformPoint(default);
            var (left, top0) = (Math.Round(place.X * scale), Math.Round(place.Y * scale));
            var picture = WindowPicture.Of(window);
            var (outside, inside) = (picture.At(left + 20 * scale - 1, top0 + 30 * scale), picture.At(left + 20 * scale, top0 + 30 * scale));
            ctx.Expect(outside == 0xFFFFFF && inside == 0xFF0000,
                $"canvas.layers: with {layers} layers at a scale of {scale}, the edge should be white and red, not {outside:X6} and {inside:X6}");
            window.Close();
        }
    }

    /// <summary>TepCanvasPicturesDemoView: canvas.pictures. A picture that gets another size stays there in every frame.</summary>
    private static async Task CheckCanvasPicturesAsync(HarnessContext ctx)
    {
        await Task.Delay(800);
        var origin = ctx.Root.TransformToVisual(null).TransformPoint(default);
        var scale = ctx.Root.XamlRoot.RasterizationScale;
        string[] names = { "vector", "pixels", "filtered" };
        var boxes = names.Select(id => ctx.BoundsOf(
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id)!)).ToArray();
        int[] Colors()
        {
            var picture = WindowPicture.Of(ctx.Window);
            return boxes.Select(b => picture.At((origin.X + b.Left + 20) * scale, (origin.Y + b.Top + 20) * scale)).ToArray();
        }
        static bool IsGreen(int color) => new[] { 16, 8, 0 }.All(shift => Math.Abs((color >> shift & 255) - (0x20C040 >> shift & 255)) <= 6);
        int Images() => ctx.All().OfType<Image>().Count();
        ctx.Expect(Colors().All(IsGreen), $"canvas.pictures: the pictures should be there at first ({string.Join(" ", Colors().Select(c => $"{c:X6}"))})");
        var atRest = Images();

        var frames = new List<int[]>();
        void OnRendering(object? sender, object e) => frames.Add(Colors());
        Microsoft.UI.Xaml.Media.CompositionTarget.Rendering += OnRendering;
        // More sizes than are kept, and then the first one again.
        for (var size = 0; size < 20; size++)
        {
            await ctx.InvokeButtonAsync("Size");
            await Task.Delay(120);
        }
        Microsoft.UI.Xaml.Media.CompositionTarget.Rendering -= OnRendering;
        ctx.Expect(frames.Count >= 60, $"canvas.pictures: there should be frames to look at, not {frames.Count}");
        for (var i = 0; i < names.Length; i++)
        {
            var without = frames.Count(f => !IsGreen(f[i]));
            ctx.Expect(without == 0, $"canvas.pictures: '{names[i]}' was missing in {without} of {frames.Count} frames");
        }
        await Task.Delay(300);
        for (var i = 0; i < 30 && Images() != atRest; i++) await Task.Delay(100); // longer where frames take longer
        ctx.Expect(Images() == atRest, $"canvas.pictures: what stood in for a picture should be gone, {atRest} images and not {Images()}");
        await ctx.CaptureAsync("resized");
    }

    /// <summary>Six files, none of them quick to draw, with a stripe for each pixel of 40 points at 150%.</summary>
    private static void WriteManyPictures()
    {
        for (var file = 0; file < 6; file++)
        {
            var details = string.Concat(Enumerable.Range(0, 60 + 40 * file).Select(k =>
                $"<path d=\"M{k % 60} {30 + k % 27} C 10 40 30 35 {k % 41} {30 + k % 29} S 50 50 {k % 23} 59 Z\" fill=\"#20C040\" stroke=\"#20C040\" stroke-width=\"0.3\"/>"));
            var stripes = string.Concat(Enumerable.Range(0, 30).Select(k => $"<rect x=\"{k * 2}\" width=\"1\" height=\"20\" fill=\"#000000\"/>"));
            File.WriteAllText(Path.Combine(AppContext.BaseDirectory, "Assets", $"tepui-many-{file}.svg"),
                "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 60 60\"><rect width=\"60\" height=\"60\" fill=\"#20C040\"/>"
                + $"<rect width=\"60\" height=\"20\" fill=\"#FFFFFF\"/>{stripes}{details}</svg>");
        }
    }

    /// <summary>TepManyPicturesDemoView: canvas.many, canvas.sharp.</summary>
    /// Nobody touches the window until the timers are done: only they may move it.
    /// <summary>TepOwnSchemeDemoView: theme.preferred, .preferredColorScheme of a cover and of the window.</summary>
    private static async Task CheckOwnSchemeAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        var system = ctx.Root.ActualTheme;
        var frame = (FrameworkElement)ctx.Root.XamlRoot.Content;
        void Expect(string part, ElementTheme theme, string when) => ExpectScheme(ctx, part, theme, when);
        async Task PressAsync(string title)
        {
            var button = ctx.AllIncludingPopups().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == title);
            ((IInvokeProvider)FrameworkElementAutomationPeer.CreatePeerForElement(button).GetPattern(PatternInterface.Invoke)).Invoke();
            await Task.Delay(700);
        }

        var other = system == ElementTheme.Dark ? ElementTheme.Light : ElementTheme.Dark;
        var otherName = other == ElementTheme.Dark ? "dark" : "light";
        Expect("Page", system, "at the start");

        await PressAsync("Cover");
        Expect("Cover", ElementTheme.Dark, "opened");
        // It goes up to the window's edge, behind the title bar's buttons.
        var titleBar = ctx.Window.AppWindow.TitleBar;
        ctx.Expect(titleBar.PreferredTheme.ToString() == "Dark", $"theme.preferred: under a dark cover the title bar's buttons are {titleBar.PreferredTheme}");
        Expect("Page", system, "under a cover");
        await PressAsync("Ask");
        Expect("Sheet", ElementTheme.Dark, "opened from a dark cover");
        await ctx.CaptureAsync("sheet");
        await PressAsync("Close");
        await PressAsync("Cover light");
        Expect("Cover", ElementTheme.Light, "changed");
        await PressAsync("As the window");
        Expect("Cover", system, "without a wish");
        // The system's theme changes while the cover is up.
        frame.RequestedTheme = other;
        await Task.Delay(700);
        Expect("Cover", other, "without a wish in a window that changes");
        frame.RequestedTheme = ElementTheme.Default;
        await Task.Delay(700);
        await PressAsync("Uncover");
        ctx.Expect(titleBar.PreferredTheme.ToString() == system.ToString(), $"theme.preferred: without the cover the title bar's buttons are {titleBar.PreferredTheme}");

        await PressAsync($"Window {otherName}");
        Expect("Page", other, "with the window's wish");
        ctx.Expect(frame.ActualTheme == other, "theme.preferred: the title bar should follow the window's wish");
        ctx.Expect(titleBar.PreferredTheme.ToString() == other.ToString(), "theme.preferred: and so should its buttons");
        await ctx.CaptureAsync("window");
        await PressAsync("Cover");
        Expect("Cover", other, "without a wish in a window that has one");
        await PressAsync("Uncover");
        await PressAsync("As the system");
        Expect("Page", system, "after the window's wish");
    }

    /// <summary>The same, dark and with a light cover from the start: nothing is in the window yet when the views are made.</summary>
    private static async Task CheckOwnSchemeAtStartAsync(HarnessContext ctx)
    {
        await Task.Delay(800);
        ExpectScheme(ctx, "Page", ElementTheme.Dark, "dark from the start");
        ExpectScheme(ctx, "Cover", ElementTheme.Light, "there from the start", hasButtons: false);
    }

    /// <summary>The colors of the samples of a page, a cover or a sheet in TepOwnSchemeDemoView.</summary>
    private static void ExpectScheme(HarnessContext ctx, string part, ElementTheme theme, string when, bool hasButtons = true)
    {
        TextBlock? Text(string text) => ctx.AllIncludingPopups().OfType<TextBlock>().FirstOrDefault(t => t.Text == text);
        static Windows.UI.Color? ColorOf(Brush? brush) => (brush as SolidColorBrush)?.Color;
        // Dark text is on a light ground, and the other way round.
        static bool IsLight(Windows.UI.Color? c) => c is { } color && color.R + color.G + color.B > 380;

        var isDark = theme == ElementTheme.Dark;
        var it = $"theme.preferred: {when}, the {part.ToLowerInvariant()}'s";
        ctx.Expect(Text($"{part} {(isDark ? "dark" : "light")}") is not null, $"{it} views should be told that they are {theme}");
        var usual = Text($"{part} usual");
        ctx.Expect(usual?.ActualTheme == theme, $"{it} theme should be {theme}, not {usual?.ActualTheme}");
        ctx.Expect(IsLight(ColorOf(usual?.Foreground)) == isDark, $"{it} text is {ColorOf(usual?.Foreground)}");
        var secondary = ColorOf(Text($"{part} secondary")?.Foreground);
        ctx.Expect(IsLight(secondary) == isDark, $"{it} secondary text is {secondary}");
        var red = ColorOf(Text($"{part} red")?.Foreground);
        ctx.Expect(red == (isDark ? Windows.UI.Color.FromArgb(255, 255, 69, 58) : Windows.UI.Color.FromArgb(255, 230, 51, 51)), $"{it} red is {red}");
        DependencyObject? at = Text($"{part} grouped");
        while (at is not null and not Border { BorderThickness.Left: 1 }) at = VisualTreeHelper.GetParent(at);
        var card = ColorOf((at as Border)?.Background);
        // A veil of white: thin over a dark ground, thick over a light one.
        ctx.Expect(card is { } veil && veil.A < 64 == isDark, $"{it} group has the background {card}");
        if (!hasButtons) return;
        // The accent has a pale shade for dark surroundings, with dark text, and a deep one for light ones.
        foreach (var name in new[] { "prominent", "tinted" })
        {
            at = Text($"{part} {name}");
            while (at is not null and not ContentPresenter { Name: "ContentPresenter" }) at = VisualTreeHelper.GetParent(at);
            var (ground, text) = (ColorOf((at as ContentPresenter)?.Background), ColorOf((at as ContentPresenter)?.Foreground));
            ctx.Expect(ground is not null && IsLight(ground) != IsLight(text), $"{it} {name} button has {text} on {ground}");
        }
    }

    private static async Task CheckTimersAsync(HarnessContext ctx)
    {
        await Task.Delay(3000);
        ctx.Expect(ctx.TextBlockWith("Ticks 5") is not null, "stateflow.timers: a timer on the main run loop should have ticked five times and stopped");
        ctx.Expect(ctx.TextBlockWith("Later done") is not null, "stateflow.timers: a timer that another one leaves behind should have fired");

        void Press(string title) =>
            (FrameworkElementAutomationPeer.CreatePeerForElement(ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == title)!).GetPattern(PatternInterface.Invoke) as IInvokeProvider)!.Invoke();
        Press("Perform");
        await Task.Delay(1000);
        ctx.Expect(ctx.TextBlockWith("Performed") is not null, "stateflow.timers: RunLoop.main.perform should have run");

        async Task<int> WakesAsync()
        {
            Press("Count wakes");
            await Task.Delay(300);
            return int.Parse(ctx.Find<TextBlock>(t => t.Text.StartsWith("Wakes "))!.Text[6..]);
        }
        var before = await WakesAsync();
        await Task.Delay(3000);
        var wakes = await WakesAsync() - before;
        // The first press itself takes a few.
        ctx.Expect(wakes <= 8, $"stateflow.timers: a window without timers should rest, not wake {wakes} times in three seconds");
    }

    private static async Task CheckManyPicturesAsync(HarnessContext ctx)
    {
        await Task.Delay(800);
        var scale = ctx.Root.XamlRoot.RasterizationScale;
        FrameworkElement? Named(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id);
        static int Blue(int color) => color & 0xFF;

        // A picture is as sharp where its drawing or its canvas is enlarged.
        double Contrast(string id, double y)
        {
            var (at, picture) = (Named(id)!.TransformToVisual(null).TransformPoint(default), WindowPicture.Of(ctx.Window));
            var row = Enumerable.Range(0, (int)(40 * scale)).Select(x => (double)Blue(picture.At(Math.Round(at.X * scale) + x, (at.Y + y) * scale))).ToList();
            return row.Skip(1).Zip(row, (a, b) => Math.Abs(a - b)).Average();
        }
        var plain = Contrast("many", 6);
        foreach (var (name, contrast) in new[] { ("an enlarged drawing", Contrast("many", 426)), ("an enlarged canvas", Contrast("effect", 6)) })
            ctx.Expect(contrast > 0.8 * plain, $"canvas.sharp: in {name} a picture should be as sharp as others, {plain:F0} and not {contrast:F0}");

        string Missing()
        {
            if (Named("many") is not { } view) return "the canvas";
            var (at, picture) = (view.TransformToVisual(null).TransformPoint(default), WindowPicture.Of(ctx.Window));
            // Near the lower left of each: green is dark in blue, and what is behind is white.
            return string.Join(", ", Enumerable.Range(0, 6).Where(file => Enumerable.Range(0, 8).Any(column =>
                Blue(picture.At((at.X + column * 70 + 4) * scale, (at.Y + file * 70 + 28) * scale)) > 0x80)));
        }
        ctx.Expect(Missing() == "", $"canvas.many: pictures should be there at first, not without {Missing()}");
        var random = new Random(1); // the same each time
        var without = new List<string>();
        var (seen, lacking, worst) = (0, new List<string>(), 0);
        var run = 0;
        void Watch(object? sender, object e)
        {
            if (Named("many") is not { IsLoaded: true } view) return;
            var (at, shot) = (view.TransformToVisual(null).TransformPoint(default), WindowPicture.Of(ctx.Window));
            bool IsRed(double y) => shot.At((at.X + 520) * scale, (at.Y + y) * scale) is var c && (c >> 16 & 0xFF) > 0xC0 && (c & 0xFF) < 0x40;
            if (!IsRed(440) && !IsRed(470)) return;
            seen++;
            var m = Missing();
            if (m == "" || m == "the canvas") { run = 0; return; }
            worst = Math.Max(worst, ++run);
            lacking.Add(m);
        }
        Microsoft.UI.Xaml.Media.CompositionTarget.Rendering += Watch;
        for (var step = 0; step < 24; step++)
        {
            var action = random.Next(6) switch { 0 => "Hide", <= 2 => "Other", _ => "Size" };
            await ctx.InvokeButtonAsync(action);
            if (action == "Hide")
            {
                await Task.Delay(random.Next(30, 700));
                await ctx.InvokeButtonAsync("Hide");
            }
            // Some more soon after each other, as when a window is resized, and then a rest.
            for (var more = random.Next(8); more > 0; more--)
            {
                await Task.Delay(random.Next(5, 60));
                await ctx.InvokeButtonAsync(random.Next(3) == 0 ? "Other" : "Size");
            }
            await Task.Delay(700);
            if (Missing() is { Length: > 0 } missing) without.Add($"{step}: {missing}");
        }

        // As in a drag, much sooner after each other than the harness presses a button. Only stand-ins have a number of pixels.
        string Kinds()
        {
            var images = VisualTreeDump.Walk(Named("many")!).OfType<Image>().ToList();
            var standIns = images.Count(i => i.Source is Microsoft.UI.Xaml.Media.Imaging.SvgImageSource svg && double.IsFinite(svg.RasterizePixelWidth));
            return $"{standIns} stand-ins and {images.Count - standIns} pictures";
        }
        Microsoft.UI.Xaml.Automation.Provider.IInvokeProvider Press(string name) =>
            (Microsoft.UI.Xaml.Automation.Provider.IInvokeProvider)Microsoft.UI.Xaml.Automation.Peers.FrameworkElementAutomationPeer
                .CreatePeerForElement(ctx.All().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == name))
                .GetPattern(Microsoft.UI.Xaml.Automation.Peers.PatternInterface.Invoke);
        var (size, other) = (Press("Size"), Press("Other"));
        // The same pictures at another place, again and again, some of them while they are being replaced.
        for (var quick = 0; quick < 30; quick++)
        {
            (random.Next(4) == 0 ? size : other).Invoke();
            await Task.Delay(random.Next(5) == 0 ? 700 : random.Next(40, 260));
        }
        var passing = new List<string>();
        for (var quick = 0; quick < 13; quick++)
        {
            size.Invoke();
            await Task.Delay(30);
            passing.Add(Kinds());
        }
        await Task.Delay(900);
        for (var i = 0; i < 40 && Kinds() != "0 stand-ins and 49 pictures"; i++) await Task.Delay(100); // longer on a busy PC
        var atRest = Kinds();
        Microsoft.UI.Xaml.Media.CompositionTarget.Rendering -= Watch;
        ctx.Expect(lacking.Count == 0, $"canvas.many: pictures were missing in {lacking.Count} of {seen} frames, {worst} at a time: {string.Join(" | ", lacking.Take(10))}");
        ctx.Expect(without.Count == 0, $"canvas.many: files whose pictures stayed away after a step: {string.Join("; ", without)}");
        ctx.Expect(passing.Contains("49 stand-ins and 0 pictures"),
            $"canvas.many: while the size keeps changing there should be only stand-ins, not {string.Join(", then ", passing)}");
        ctx.Expect(atRest == "0 stand-ins and 49 pictures", $"canvas.many: at rest there should be only the pictures, not {atRest}");
    }

    /// <summary>TepLostFocusDemoView: focus.lost.</summary>
    private static async Task CheckLostFocusAsync(HarnessContext ctx)
    {
        object? Focused() => Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
        string Name(object? element) => element is FrameworkElement { IsLoaded: true } view ? VisualTreeDump.TextOf(view) ?? view.GetType().Name : "nothing";
        Button The(string name) => ctx.All().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == name);
        void Next() => Microsoft.UI.Xaml.Input.FocusManager.TryMoveFocus(
            Microsoft.UI.Xaml.Input.FocusNavigationDirection.Next, new() { SearchRoot = ctx.Root.XamlRoot.Content });
        async Task Press(string focused, string pressed)
        {
            The(focused).Focus(FocusState.Pointer);
            await Task.Delay(100);
            await ctx.InvokeButtonAsync(pressed);
            await Task.Delay(200);
        }

        // focus.controls: a control that the person goes to tells the app, and so does one that is left.
        async Task Go(Control to, string words, FocusState how = FocusState.Keyboard)
        {
            to.Focus(how);
            await ctx.ExpectSoonAsync(words, $"focus.controls: with the focus on {Name(Focused())}");
        }
        foreach (var how in new[] { FocusState.Keyboard, FocusState.Pointer })
        {
            await Go(The("Held"), "Held has the focus", how);
            await Go(The("Next"), "Held has no focus", how);
            var count = ctx.Find<NumberBox>(_ => true)!;
            await Go(count, "Focus in count", how);
            ctx.Expect(Focused() is TextBox field && VisualTreeDump.Walk(count).Contains(field), $"focus.controls: the stepper's field should keep the focus, not {Name(Focused())}");
            await Go(ctx.Find<ComboBox>(_ => true)!, "Focus in size", how);
            ctx.Find<ComboBox>(_ => true)!.IsDropDownOpen = true;
            await Task.Delay(400);
            ctx.ExpectText("Focus in size");
            ctx.Find<ComboBox>(_ => true)!.IsDropDownOpen = false;
            await Task.Delay(400);
            await Go(The("Next"), "Focus in none", how);

            // One that is disabled gives it up for good, also when a part of it has it.
            foreach (var (control, part) in new[] { ((Control)count, "count"), (ctx.Find<ComboBox>(_ => true)!, "size") })
            {
                await Go(control, $"Focus in {part}", how);
                foreach (var isEnabled in new[] { false, true })
                {
                    await ctx.InvokeButtonAsync("Lock");
                    await ctx.ExpectSoonAsync("Focus in none", $"focus.controls: with the {part} control {(isEnabled ? "enabled again" : "disabled")}");
                    ctx.Expect(control.IsEnabled == isEnabled && Focused() is not (TextBox or ComboBox or Button),
                        $"focus.controls: the {part} control should have given up the focus, {Name(Focused())} has it");
                }
            }
        }
        ctx.ExpectText("Held has no focus");

        for (var round = 0; round < 2; round++)
        {
            await Press("Search", "Search");
            ctx.Expect(!The("Search").IsEnabled && Name(Focused()) == "Search", $"focus.lost: a disabled button should keep the focus, not {Name(Focused())}");
            await Task.Delay(900);
            ctx.Expect(The("Search").IsEnabled && Name(Focused()) == "Search", $"focus.lost: an enabled button should have the focus again, not {Name(Focused())}");
        }
        // It can still go elsewhere from there, for the person and for the app.
        await Press("Search", "Search");
        Next();
        ctx.Expect(Name(Focused()) == "Next", $"focus.lost: Tab should go on from a disabled button to the next, not to {Name(Focused())}");
        await Task.Delay(900);
        await Press("Search", "Search");
        The("Turn").Focus(FocusState.Programmatic);
        ctx.Expect(Name(Focused()) == "Turn", $"focus.lost: the app should be able to move the focus from a disabled button, not {Name(Focused())}");
        await Task.Delay(900);

        // What the app follows, and any text field, loses the focus for good.
        TextBox Field(string name) => ctx.All().OfType<TextBox>().First(b => b.PlaceholderText == name);
        async Task Lock(string held, Func<Control> control)
        {
            await Task.Delay(100);
            ctx.Expect(control().FocusState != FocusState.Unfocused, $"focus.lost: {held} should have the focus first");
            await ctx.InvokeButtonAsync("Lock");
            await Task.Delay(200);
            ctx.Expect(!control().IsEnabled && Focused() is not (TextBox or Button), $"focus.lost: {held} should give up the focus when it is disabled, {Name(Focused())} has it");
            await ctx.InvokeButtonAsync("Lock");
            await Task.Delay(200);
            ctx.Expect(control().IsEnabled && Focused() is not (TextBox or Button), $"focus.lost: {held} shouldn't get the focus back, {Name(Focused())} has it");
        }
        for (var round = 0; round < 2; round++)
        {
            Field("First").Focus(FocusState.Pointer);
            await Task.Delay(100);
            ctx.ExpectText("First has the focus");
            await Lock("First", () => Field("First"));
            ctx.ExpectText("First has no focus");
            Field("Last").Focus(FocusState.Pointer);
            await Lock("Last", () => Field("Last"));
            await ctx.InvokeButtonAsync("Hold");
            ctx.ExpectText("Held has the focus");
            await Lock("Held", () => The("Held"));
            ctx.ExpectText("Held has no focus");
        }

        for (var round = 0; round < 4; round++)
        {
            await Press("Placed", "Turn");
            ctx.Expect(Name(Focused()) == "nothing", $"focus.lost: nothing should get the focus of a button made anew, not {Name(Focused())} (round {round})");
            ctx.ExpectText("First has no focus");
        }
        await Press("Start over", "Start over");
        ctx.Expect(!The("Start over").IsEnabled && ReferenceEquals(Focused(), Field("First")), $"focus.lost: a button that is disabled as the app moves the focus shouldn't keep it, {Name(Focused())} has it");
        ctx.ExpectText("First has the focus");
        await Press("Goes away", "Goes away");
        ctx.Expect(Name(Focused()) == "nothing", $"focus.lost: nothing should get the focus of a button that is gone, not {Name(Focused())}");
        ctx.ExpectText("First has no focus");
        Next();
        await Task.Delay(100);
        ctx.ExpectText("First has the focus");
    }

    /// <summary>TepMenusWhenOpenedDemoView: menu.context.filled.</summary>
    private static async Task CheckFilledMenusAsync(HarnessContext ctx)
    {
        IReadOnlyList<Microsoft.UI.Xaml.Controls.Primitives.Popup> Open() => VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot);
        IEnumerable<MenuFlyoutItem> Items() => Open().SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<MenuFlyoutItem>();
        // As a right click does, or the menu key.
        async Task<List<MenuFlyoutItem>> Ask(string name)
        {
            var button = ctx.All().OfType<Button>().First(b => VisualTreeDump.TextOf(b) == name);
            FrameworkElementAutomationPeer.CreatePeerForElement(button).ShowContextMenu();
            await Task.Delay(400);
            return Items().ToList();
        }
        async Task CloseAll()
        {
            foreach (var popup in Open()) popup.IsOpen = false;
            await Task.Delay(300);
        }

        await ctx.InvokeButtonAsync("Count");
        ctx.ExpectText("Chosen: 0 made");
        for (var round = 0; round < 2; round++)
        {
            var items = await Ask("Row 3");
            ctx.Expect(items is [{ Text: "Choose 3 one" }], $"menu.context.filled: the menu should open with its item (round {round}: {string.Join(", ", items.Select(i => i.Text))})");
            if (items is not [var item]) return;
            ctx.Expect(item.KeyboardAcceleratorTextOverride == "Ctrl+Shift+K" && item.KeyboardAccelerators.All(a => !a.IsEnabled), $"menu.context.filled: the shortcut should only be written, was '{item.KeyboardAcceleratorTextOverride}'");
            await CloseAll();
        }
        await ctx.InvokeButtonAsync("Count");
        ctx.ExpectText("Chosen: 1 made");
        // What was opened follows the app, and what wasn't is made as it is by then.
        await ctx.InvokeButtonAsync("Rename");
        ctx.Expect(await Ask("Row 3") is [{ Text: "Choose 3 two" }], "menu.context.filled: an opened menu should follow the app");
        await CloseAll();
        ctx.Expect(await Ask("Row 4") is [{ Text: "Choose 4 two" }], "menu.context.filled: a menu should open as the app is by then");
        await ctx.InvokePopupButtonAsync("Choose 4 two");
        await Task.Delay(300);
        ctx.ExpectText("Chosen: 4 two");
        await CloseAll();
        ctx.Expect(await Ask("Swiped") is [{ Text: "Choose swipe" }], "menu.context.filled: swipe actions should open from a right click");
        await CloseAll();
        for (var round = 0; round < 2; round++)
        {
            await Ask("Both");
            var both = string.Join(" ", Open().SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<MenuFlyoutItemBase>().Select(i => i is MenuFlyoutItem { Text: var text } ? text : "|"));
            ctx.Expect(both == "Choose menu | Choose leading | Choose trailing", $"menu.context.filled: a context menu and swipe actions should open together (round {round}: {both})");
            if (round == 0) await CloseAll();
        }
        await ctx.InvokePopupButtonAsync("Choose trailing");
        await ctx.ExpectSoonAsync("Chosen: trailing", "menu.context.filled: a swipe action beside a context menu should act");
        await CloseAll();
        await Ask("Empty");
        ctx.Expect(Open().Count == 0, "menu.context.filled: a menu with nothing in it shouldn't show");
        await Ask("Slides");
        ctx.Expect(Open().SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<Slider>().Any(), "menu.context.filled: a menu of views should show them");
        await CloseAll();
    }

    /// <summary>PointerStylesDemoView: gestures.pointer-style.</summary>
    private static async Task CheckPointerStylesAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("initial");
        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "gestures.pointer-style: the harness window is not in the foreground, so the mouse was not used"); return; }
        async Task ExpectAsync(string where, Windows.Foundation.Point at, string expected)
        {
            await mouse.MoveAsync(at);
            var shown = "";
            for (var i = 0; i < 20 && (shown = HarnessMouse.PointerNow()) != expected; i++) await Task.Delay(50);
            ctx.Expect(shown == expected, $"gestures.pointer-style: over {where} the pointer should be '{expected}', not '{shown}'");
        }
        Windows.Foundation.Point Middle(string text)
        {
            var bounds = ctx.BoundsOfText(text)!.Value;
            return new((bounds.Left + bounds.Right) / 2, (bounds.Top + bounds.Bottom) / 2);
        }
        var (left, right) = (Middle("Left"), Middle("Right"));
        await ExpectAsync("a plain view", Middle("Plain"), "arrow");
        await ExpectAsync("a link", Middle("Link"), "hand");
        await ExpectAsync("a view in a stack with a style", left, "columns");
        await ExpectAsync("the space between its views", new((left.X + right.X) / 2, left.Y), "columns");
        await ExpectAsync("a view with a style of its own in it", right, "cross");
        await ExpectAsync("a view that hides it", Middle("Hidden"), "none");
        await ExpectAsync("a view that pushes a cursor", Middle("Hovered"), "text");
        await ExpectAsync("a plain view after that", Middle("Plain"), "arrow");
        await ExpectAsync("a view that will lose its style", Middle("Changing"), "rows");
        await ctx.InvokeButtonAsync("Change");
        await ExpectAsync("a plain view in between", Middle("Plain"), "arrow");
        await ExpectAsync("a view that lost its style", Middle("Changing"), "arrow");
        await ctx.InvokeButtonAsync("Change");
        await ExpectAsync("a view that has its style again", Middle("Changing"), "rows");
    }

    /// <summary>PageLooksDemoView: navigation.looks, styles.button-shapes and present.sheet.looks.</summary>
    private static async Task CheckPageLooksAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("page");
        Button? Back() => ctx.All().OfType<Button>().FirstOrDefault(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Back" && b.Visibility == Visibility.Visible && b.ActualWidth > 0);
        Grid? BarOf(string title)
        {
            DependencyObject? at = ctx.TextBlockWith(title);
            while (at is not null and not Grid { Background: SolidColorBrush { Color: { R: 51, B: 204 } } }) at = VisualTreeHelper.GetParent(at);
            return at as Grid;
        }
        var (over, under) = (ctx.TextBlockWith("Page"), ctx.TextBlockWith("Three of nine"));
        ctx.Expect(over is not null && under is not null && ctx.BoundsOf(under).Y >= ctx.BoundsOf(over).Bottom - 1 && Math.Abs(ctx.BoundsOf(under).X - ctx.BoundsOf(over).X) <= 1 && under.FontSize < over.FontSize,
            "navigation.looks: the subtitle should be below the title, and smaller");
        var bar = BarOf("Three of nine");
        ctx.Expect(bar is { Background: SolidColorBrush { Color: { R: 51, B: 204 } } } && ctx.BoundsOf(bar).X < 1 && Math.Abs(bar.ActualWidth - bar.XamlRoot.Size.Width) < 2,
            $"navigation.looks: the title's row should have its color from edge to edge ({(bar is null ? "no row" : ctx.BoundsOf(bar))})");

        double Corner(string name) => ctx.All().OfType<Button>().First(b => (b.Content as string ?? (b.Content as TextBlock)?.Text ?? Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b)) == name).CornerRadius.TopLeft;
        var circle = ctx.All().OfType<Button>().First(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Circle");
        ctx.Expect(Corner("Rounded") == 10 && Corner("Usual") == 4, $"styles.button-shapes: corners of 10, and 4 of its own ({Corner("Rounded")}, {Corner("Usual")})");
        ctx.Expect(Math.Abs(Corner("Capsule") - 16) < 1, $"styles.button-shapes: a capsule's corners should be half its height ({Corner("Capsule")})");
        ctx.Expect(Math.Abs(circle.ActualWidth - circle.ActualHeight) < 1.5 && Math.Abs(circle.CornerRadius.TopLeft - circle.ActualHeight / 2) < 1,
            $"styles.button-shapes: a circle should be as wide as high ({circle.ActualWidth} x {circle.ActualHeight}, corners {circle.CornerRadius.TopLeft})");

        double Symbol(string id) => ctx.All().OfType<FontIcon>().FirstOrDefault(i => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(i) == id)?.FontSize ?? 0;
        ctx.Expect(Symbol("usual symbol") > 0 && Math.Abs(Symbol("large symbol") / Symbol("usual symbol") - 1.28) < 0.01, $"styles.symbol-scale: a large symbol should be 1.28 times as large ({Symbol("usual symbol")}, {Symbol("large symbol")})");

        await ctx.InvokeButtonAsync("Show the sheet");
        await Task.Delay(500);
        if (ctx.OpenDialog() is { } sheet)
        {
            await ctx.CaptureAsync("sheet");
            ctx.Expect(sheet.CornerRadius.TopLeft == 24, $"present.sheet.looks: its corners should be 24, not {sheet.CornerRadius.TopLeft}");
            var content = (FrameworkElement)sheet.Content;
            var at = content;
            for (DependencyObject? up = content; up is not null; up = VisualTreeHelper.GetParent(up)) if (up is Border { Name: "BackgroundElement" } back) at = back;
            var picture = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await picture.RenderAsync(at);
            var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await picture.GetPixelsAsync());
            var spot = (picture.PixelHeight / 2 * picture.PixelWidth + 12) * 4;
            ctx.Expect(pixels[spot] < 8 && Math.Abs(pixels[spot + 1] - 128) < 4 && pixels[spot + 2] < 8,
                $"present.sheet.looks: it should be green (BGR {pixels[spot]},{pixels[spot + 1]},{pixels[spot + 2]})");
            ctx.Expect(pixels[3] == 0, "present.sheet.looks: nothing should be drawn outside of its corners");
            await ctx.InvokePopupButtonAsync("Close the sheet");
            await Task.Delay(500);
        }
        else ctx.Expect(false, "present.sheet.looks: the sheet should open");

        await ctx.InvokeButtonAsync("With a way back");
        await Task.Delay(400);
        ctx.Expect(Back() is not null && BarOf("Third") is null, "navigation.looks: a page that says nothing should have a way back, and no color");
        await ctx.InvokeButtonAsync("Back");
        await Task.Delay(400);
        ctx.Expect(BarOf("Three of nine") is not null, "navigation.looks: the first page should have its color again");
        await ctx.InvokeButtonAsync("Without a way back");
        await Task.Delay(400);
        ctx.Expect(ctx.TextBlockWith("Second") is not null && Back() is null, "navigation.looks: the way back should be hidden");
        ctx.Expect(ctx.TextBlockWith("Three of nine") is null or { ActualHeight: 0 } or { Visibility: Visibility.Collapsed }, "navigation.looks: the next page has no subtitle");
    }

    /// <summary>BarLooksDemoView: styles.bar-text, styles.hidden-tab-bar, styles.radio-row, controls.date-picker.</summary>
    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_layoutinrow_session();

    /// <summary>LayoutInRowDemoView: layout.layout-in-row.</summary>
    private static async Task CheckLayoutInRowAsync(HarnessContext ctx)
    {
        foreach (var text in new[] { "row", "much longer", "a", "much longer still" })
        {
            await Task.Delay(500);
            if (ctx.BoundsOfText(text) is not { } first || ctx.BoundsOfText("two") is not { } second || Identified(ctx, "rest") is not { } view)
            {
                ctx.Expect(false, $"layout.layout-in-row: '{text}', 'two' and the color should show");
                return;
            }
            var rest = ctx.BoundsOf(view);
            ctx.Expect(Math.Abs(first.Y - second.Y) < 1.5 && Math.Abs(second.X - first.Right - 10) < 2.5, $"layout.layout-in-row: with '{text}' both texts should be on one line, 10 apart ({first}, {second})");
            ctx.Expect(Math.Abs(rest.X - second.Right) < 3 && Math.Abs(rest.Right - first.X - 400) < 3, $"layout.layout-in-row: with '{text}' the color should have the rest of the row ({rest} after {second})");
            await ctx.CaptureAsync(text.Replace(' ', '-'));
            await ctx.InvokeButtonAsync("Next");
        }
    }

    [DllImport("TepApp")]
    private static extern ulong tepui_demo_create_winui_askedlooks_session();

    /// <summary>TepAskedLooksDemoView: styles.badge-prominence, menu.stays-open, scrolling.clip, text.by-writing, toolbar.hidden-bottom.</summary>
    private static async Task CheckAskedLooksAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("shown");
        // styles.badge-prominence
        var badges = ctx.All().OfType<InfoBadge>().OrderBy(b => ctx.BoundsOf(b).X).ToList();
        var colors = badges.Select(b => (b.Background as SolidColorBrush)?.Color).ToList();
        ctx.Expect(badges.Count == 3 && badges.All(b => b.Value == 7), $"styles.badge-prominence: there should be three numbers ({string.Join(", ", badges.Select(b => b.Value))})");
        ctx.Expect(ctx.TextBlockWith("new") is { Foreground: SolidColorBrush { Color: var ink } } && ink.R > ink.G && ink.R > ink.B, "styles.badge-prominence: a badge with a word should show the word, in red when increased");
        if (badges.Count == 3)
        {
            ctx.Expect(colors.Distinct().Count() == 3 && colors[1] is { } red && red.R > red.G && red.R > red.B, $"styles.badge-prominence: increased should be red, decreased another color than the usual ({string.Join(", ", colors)})");
            ctx.Expect(badges.Take(3).Select(b => Math.Round(b.ActualHeight)).Distinct().Count() == 1, $"styles.badge-prominence: they should be as high as one another ({string.Join(", ", badges.Select(b => b.ActualHeight))})");
        }

        // menu.stays-open
        IEnumerable<MenuFlyoutItem> Items() => VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<MenuFlyoutItem>();
        async Task Choose(string name)
        {
            if (Items().FirstOrDefault(i => i.Text == name) is not { } item) { ctx.Expect(false, $"menu.stays-open: '{name}' should be in an open menu"); return; }
            var peer = FrameworkElementAutomationPeer.CreatePeerForElement(item);
            if (peer.GetPattern(PatternInterface.Toggle) is Microsoft.UI.Xaml.Automation.Provider.IToggleProvider toggle) toggle.Toggle();
            else ((Microsoft.UI.Xaml.Automation.Provider.IInvokeProvider)peer.GetPattern(PatternInterface.Invoke)).Invoke();
            await Task.Delay(400);
        }
        var opener = ctx.All().OfType<DropDownButton>().First();
        opener.Flyout.ShowAt(opener);
        await Task.Delay(400);
        await Choose("Add one");
        await Choose("Add one");
        ctx.ExpectText("Counted 2, plain");
        await Choose("Marked");
        ctx.ExpectText("Counted 2, marked");
        ctx.Expect(Items().Count() == 3 && Items().OfType<ToggleMenuFlyoutItem>().All(t => t.IsChecked), "menu.stays-open: the menu should be open still, with its toggle on");
        await Choose("Add ten");
        ctx.ExpectText("Counted 12, marked");
        ctx.Expect(!Items().Any(), "menu.stays-open: another item should close it");
        opener.Flyout.ShowAt(opener);
        await Task.Delay(400);
        opener.Flyout.Hide();
        await Task.Delay(400);
        ctx.Expect(!Items().Any(), "menu.stays-open: it should close as usual otherwise");

        // scrolling.clip
        var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
        var page = (FrameworkElement)ctx.Window.Content;
        await bitmap.RenderAsync(page);
        var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
        bool IsRedBelow(string id)
        {
            var at = Identified(ctx, id)!.TransformToVisual(page).TransformPoint(new(30, 55)); // 15 below its end
            var scale = page.XamlRoot.RasterizationScale;
            var i = ((int)(at.Y * scale) * bitmap.PixelWidth + (int)(at.X * scale)) * 4;
            return i >= 0 && i + 2 < pixels.Length && pixels[i + 2] > 200 && pixels[i] < 60 && pixels[i + 1] < 60;
        }
        ctx.Expect(IsRedBelow("shows") && !IsRedBelow("cuts"), $"scrolling.clip: what reaches beyond a scroll view should show only with .scrollClipDisabled ({IsRedBelow("shows")}, {IsRedBelow("cuts")})");

        // text.by-writing
        double StartOf(string id)
        {
            // The left end of the last line, a third as long as the first.
            var text = VisualTreeDump.Walk(Identified(ctx, id)!).OfType<TextBlock>().First();
            return text.ContentEnd.GetCharacterRect(Microsoft.UI.Xaml.Documents.LogicalDirection.Backward).X;
        }
        ctx.Expect(StartOf("writing") > 40 && StartOf("layout") < 12, $"text.by-writing: a short Hebrew line should be at the right only when asked for (at {StartOf("writing"):F0} and {StartOf("layout"):F0})");

        // toolbar.hidden-bottom
        bool ShowsBar() => ctx.All().OfType<Button>().Any(b => VisualTreeDump.TextOf(b) == "Below" && b.ActualHeight > 0 && b.IsLoaded && ctx.BoundsOf(b).Height > 0 && IsShown(b));
        static bool IsShown(DependencyObject? at) { for (; at is not null; at = VisualTreeHelper.GetParent(at)) if (at is UIElement { Visibility: Visibility.Collapsed }) return false; return true; }
        ctx.Expect(ShowsBar(), "toolbar.hidden-bottom: the bar should show at first");
        await ctx.InvokeButtonAsync("Hide the bar");
        await Task.Delay(300);
        ctx.Expect(!ShowsBar(), "toolbar.hidden-bottom: a page should be able to hide it");
        await ctx.CaptureAsync("without-bar");
        await ctx.InvokeButtonAsync("Show the bar");
        await Task.Delay(300);
        ctx.Expect(ShowsBar(), "toolbar.hidden-bottom: and to show it again");
    }

    private static async Task CheckBarLooksAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("light");
        Windows.UI.Color? Text(string title) => (ctx.TextBlockWith(title)?.Foreground as SolidColorBrush)?.Color;
        static bool IsLight(Windows.UI.Color? c) => c is { R: > 200, G: > 200, B: > 200 };
        var green = Windows.UI.Color.FromArgb(255, 0, 255, 0);
        Button? Back() => ctx.All().OfType<Button>().FirstOrDefault(b => AutomationProperties.GetName(b) == "Back" && b.Visibility == Visibility.Visible && b.ActualWidth > 0);
        Windows.UI.Color? Arrow() => Back() is { } back ? (VisualTreeDump.Walk(back).OfType<ContentPresenter>().FirstOrDefault()?.Foreground as SolidColorBrush)?.Color : null;
        ctx.Expect(IsLight(Text("Bar")) && IsLight(Text("Below")), $"styles.bar-text: .dark should make title and subtitle light ({Text("Bar")}, {Text("Below")})");

        // styles.hidden-tab-bar
        var tabs = ctx.Find<NavigationView>(_ => true)!;
        double Top(string text) => ctx.TextBlockWith(text) is { } view ? ctx.BoundsOf(view).Y : -1;
        var titleTop = Top("Bar");
        ctx.Expect(tabs.IsPaneVisible && titleTop > 40, $"styles.hidden-tab-bar: the tabs should be above the page (title at {titleTop})");
        await ctx.InvokeButtonAsync("Without tabs");
        await Task.Delay(500);
        await ctx.CaptureAsync("without-tabs");
        ctx.Expect(!tabs.IsPaneVisible && Top("Alone") is >= 0 and < 40, $"styles.hidden-tab-bar: a page that hides them should have their room (title at {Top("Alone")})");
        ctx.Expect(IsLight(Text("Alone")) && IsLight(Arrow()), $"styles.bar-text: and a light way back ({Arrow()})");
        await ctx.InvokeButtonAsync("Back");
        await Task.Delay(500);
        ctx.Expect(tabs.IsPaneVisible && Math.Abs(Top("Bar") - titleTop) < 1.5, $"styles.hidden-tab-bar: the page before should have them again (title at {Top("Bar")}, was {titleTop})");

        // styles.bar-text
        await ctx.InvokeButtonAsync("Look own");
        await Task.Delay(300);
        ctx.Expect(Text("Bar") == green && Text("Below") == green, $"styles.bar-text: title and subtitle should be green ({Text("Bar")}, {Text("Below")})");
        await ctx.InvokeButtonAsync("Without tabs");
        await Task.Delay(500);
        ctx.Expect(Arrow() == green, $"styles.bar-text: so should the way back ({Arrow()})");
        if (Back() is { } arrow)
        {
            VisualStateManager.GoToState(arrow, "PointerOver", false);
            ctx.Expect(Arrow() == green, $"styles.bar-text: also under the pointer ({Arrow()})");
        }
        await ctx.InvokeButtonAsync("Back");
        await Task.Delay(500);
        await ctx.InvokeButtonAsync("Look plain");
        await Task.Delay(300);
        var plain = Text("Bar");
        ctx.Expect(plain != green && IsLight(plain) == (((FrameworkElement)ctx.Root).ActualTheme == ElementTheme.Dark), $"styles.bar-text: a page that says nothing should have the theme's color ({plain})");
        await ctx.InvokeButtonAsync("Look bare");
        await Task.Delay(300);
        ctx.Expect(Text("Bar") == plain, $"styles.bar-text: without a color of the bar's own a scheme should change nothing ({Text("Bar")})");

        // styles.radio-row
        var radios = ctx.Find<RadioButtons>(_ => true)!;
        List<Windows.Foundation.Rect> Choices() => VisualTreeDump.Walk(radios).OfType<RadioButton>().Where(r => r.ActualHeight > 0).Select(ctx.BoundsOf).ToList();
        var row = Choices();
        ctx.Expect(row.Count == 3 && row.All(r => Math.Abs(r.Y - row[0].Y) < 1) && row[1].X >= row[0].Right - 1 && row[2].X >= row[1].Right - 1, $"styles.radio-row: the choices should be side by side ({string.Join("; ", row)})");
        await ctx.InvokeButtonAsync("Turn");
        await Task.Delay(300);
        radios = ctx.Find<RadioButtons>(r => r.ActualHeight > 0)!;
        row = Choices();
        ctx.Expect(row.Count == 3 && row.All(r => Math.Abs(r.X - row[0].X) < 1) && row[1].Y >= row[0].Bottom - 1, $"styles.radio-row: and else one below the other ({string.Join("; ", row)})");

        // controls.date-picker: .graphical
        var month = ctx.Find<CalendarView>(m => AutomationProperties.GetName(m) == "Meeting");
        var time = ctx.Find<TimePicker>(t => t.Visibility == Visibility.Visible && t.ActualHeight > 0);
        ctx.Expect(month is { ActualHeight: > 200 } && ctx.Find<CalendarDatePicker>(d => d.Visibility == Visibility.Visible) is null, "controls.date-picker: .graphical should show the month in place of the box");
        ctx.Expect(month is not null && time is not null && ctx.BoundsOf(time).Y >= ctx.BoundsOf(month).Bottom - 1, "controls.date-picker: the time should be below it");
        if (month is null) return;
        DateTime? Chosen() => month.SelectedDates.Count == 1 ? month.SelectedDates[0].LocalDateTime.Date : null;
        ctx.Expect(Chosen() == new DateTime(2026, 3, 14), $"controls.date-picker: the month should show the app's day ({Chosen()})");
        Microsoft.UI.Xaml.Automation.Provider.ISelectionItemProvider? DayOf(int number) =>
            VisualTreeDump.Walk(month).OfType<CalendarViewDayItem>().FirstOrDefault(d => d.Date.LocalDateTime.Date == new DateTime(2026, 3, number)) is { } item
                ? FrameworkElementAutomationPeer.CreatePeerForElement(item).GetPattern(PatternInterface.SelectionItem) as Microsoft.UI.Xaml.Automation.Provider.ISelectionItemProvider : null;
        ctx.Expect(DayOf(20) is not null, "controls.date-picker: no day 20");
        DayOf(20)?.Select();
        await ctx.ExpectSoonAsync("Size 0, on 3/20 9:30", "controls.date-picker: a day chosen in the month should keep the time");
        DayOf(20)?.RemoveFromSelection(); // a second click
        await Task.Delay(200);
        ctx.Expect(Chosen() == new DateTime(2026, 3, 20), $"controls.date-picker: in the month too a date should always be chosen ({Chosen()})");
        await ctx.InvokeButtonAsync("Next month");
        await ctx.ExpectSoonAsync("Size 0, on 4/20 9:30", "controls.date-picker: the app should move the date");
        ctx.Expect(Chosen() == new DateTime(2026, 4, 20), $"controls.date-picker: the month should follow the app ({Chosen()})");
        await ctx.CaptureAsync("month");
    }

    /// <summary>ZoomPagesDemoView: nav.zoom.</summary>
    private static async Task CheckZoomPagesAsync(HarnessContext ctx)
    {
        // Windows Server has animations off, and then a page is there at once. This lasts until the computer restarts at most.
        const uint setClientAreaAnimation = 0x1043;
        var wasOn = new Windows.UI.ViewManagement.UISettings().AnimationsEnabled;
        if (!wasOn) ctx.Expect(SystemParametersInfoW(setClientAreaAnimation, 0, 1, 0), "nav.zoom: animations can't be turned on");
        try { await CheckZoomPagesMovingAsync(ctx); }
        finally { if (!wasOn) SystemParametersInfoW(setClientAreaAnimation, 0, 0, 0); }
    }

    [System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true)]
    private static extern bool SystemParametersInfoW(uint action, uint number, nint value, uint flags);

    private static async Task CheckZoomPagesMovingAsync(HarnessContext ctx)
    {
        FrameworkElement? Named(string id) => ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id);
        // The places a view goes through until it stays.
        async Task<List<Windows.Foundation.Rect>> WayOf(string id)
        {
            var way = new List<Windows.Foundation.Rect>();
            void Look(object? sender, object e)
            {
                if (Named(id) is { ActualWidth: > 0 } view) way.Add(view.TransformToVisual(null).TransformBounds(new(0, 0, view.ActualWidth, view.ActualHeight)));
            }
            Microsoft.UI.Xaml.Media.CompositionTarget.Rendering += Look;
            await Task.Delay(2600);
            Microsoft.UI.Xaml.Media.CompositionTarget.Rendering -= Look;
            return way;
        }
        static string Says(Windows.Foundation.Rect r) => $"{r.X:F0},{r.Y:F0} {r.Width:F0}x{r.Height:F0}";
        if (Named("photo") is not { } first) { ctx.Expect(false, "nav.zoom: no photo"); return; }
        var photo = first.TransformToVisual(null).TransformBounds(new(0, 0, first.ActualWidth, first.ActualHeight));

        async Task CheckOpening(string button, double least)
        {
            var clock = System.Diagnostics.Stopwatch.StartNew();
            var looking = WayOf("page");
            await ctx.InvokeButtonAsync(button);
            var way = await looking;
            ctx.Expect(way.Count > 3, $"nav.zoom: '{button}' should show the page");
            if (way.Count <= 3) return;
            var (start, end) = (way[0], way[^1]);
            ctx.Expect(end.Width > 400 && end.Height > 300, $"nav.zoom: '{button}': the page should fill the window in the end ({Says(end)})");
            ctx.Expect(start.Width < end.Width * least && start.Left <= photo.Left + 1 && Math.Abs(start.Top - photo.Top) < end.Height * least,
                $"nav.zoom: '{button}': the page should start at the photo ({Says(start)}, not {Says(photo)})");
            ctx.Expect(way.Zip(way.Skip(1)).All(p => p.Second.Width >= p.First.Width - 1), $"nav.zoom: '{button}': the page should only grow");
            ctx.Expect(way.Count(r => r.Width > start.Width + 5 && r.Width < end.Width - 5) > 2, $"nav.zoom: '{button}': there should be steps between");
        }
        await CheckOpening("Open slowly", 0.2);
        await ctx.CaptureAsync("page");

        // Going back, the photo comes from the page's place.
        var page = ctx.BoundsOf(Named("page")!);
        var back = WayOf("photo");
        await ctx.InvokeButtonAsync("Back slowly");
        var returning = await back;
        ctx.Expect(returning.Count > 3 && returning[0].Width > page.Width * 0.8, $"nav.zoom: the photo should come back from the page ({(returning.Count > 0 ? Says(returning[0]) : "none")})");
        ctx.Expect(returning.Count > 3 && Math.Abs(returning[^1].Width - 60) < 1 && Math.Abs(returning[^1].Top - photo.Top) < 1, $"nav.zoom: the photo should end in its place ({(returning.Count > 0 ? Says(returning[^1]) : "none")})");

        // Also without withAnimation.
        await CheckOpening("Open", 0.6);
        await ctx.InvokeButtonAsync("Back slowly");
        await Task.Delay(2300);

        // The usual transition has nothing to do with the photo.
        var plain = WayOf("page");
        await ctx.InvokeButtonAsync("Open plain");
        ctx.Expect(await plain is { Count: > 0 } there && there.All(r => Math.Abs(r.Width - page.Width) < 1), "nav.zoom: another page should be there at once");
    }

    /// <summary>WindowStylesDemoApp: scenes.title-bar.</summary>
    private static async Task CheckWindowStylesAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("hidden");
        var main = (TepWinUIWindow)ctx.Window;
        static double Above(TepWinUIWindow window) => window.RootHost.TransformToVisual(null).TransformPoint(new(0, 0)).Y;
        static double Scale(TepWinUIWindow window) => window.RootHost.XamlRoot.RasterizationScale;
        ctx.Expect(Above(main) == 0 && Math.Abs(main.RootHost.ActualHeight - main.AppWindow.ClientSize.Height / Scale(main)) < 1.5,
            $"scenes.title-bar: the content should be as high as the window (from {Above(main)}, {main.RootHost.ActualHeight} of {main.AppWindow.ClientSize.Height / Scale(main)})");
        ctx.Expect(main.AppWindow.TitleBar.RightInset > 0, "scenes.title-bar: the window's buttons should stay");
        // Windows would keep the presses on what it takes for a title bar, and move the window with them.
        static nint At(TepWinUIWindow window, double x, double y)
        {
            var at = new NativeInput.POINT { X = (int)(x * Scale(window)), Y = (int)(y * Scale(window)) };
            var handle = WinRT.Interop.WindowNative.GetWindowHandle(window);
            NativeInput.ClientToScreen(handle, ref at);
            return NativeInput.SendMessageW(handle, 0x0084, 0, (at.Y << 16) | (at.X & 0xFFFF)); // WM_NCHITTEST
        }
        const nint HTCLIENT = 1, HTCAPTION = 2;
        ctx.Expect(At(main, 300, 12) == HTCLIENT, $"scenes.title-bar: the top edge should be the content's ({At(main, 300, 12)})");

        async Task<TepWinUIWindow?> OpenAsync(string button, string title)
        {
            await ctx.InvokeButtonAsync(button);
            TepWinUIWindow? Named() => TepWinUIApplication.OpenWindows.FirstOrDefault(w => w.Title == title);
            for (var i = 0; i < 40 && Named() is not { RootHost.ActualHeight: > 0 }; i++) await Task.Delay(100);
            await Task.Delay(500);
            ctx.Expect(Named() is not null, $"scenes.title-bar: '{button}' should open '{title}'");
            return Named();
        }
        foreach (var (button, title, room) in new[] { ("Open plain", "Plain Window", 0.0), ("Open usual", "Usual Window", TepWinUIWindow.TitleBarHeight) })
        {
            if (await OpenAsync(button, title) is not { } window) continue;
            ctx.Expect(Math.Abs(Above(window) - room) < 0.5, $"scenes.title-bar: '{title}' should have {room} above its content, not {Above(window)}");
            ctx.Expect((window.AppWindow.TitleBar.RightInset > 0) == (room > 0), $"scenes.title-bar: the buttons of '{title}' ({window.AppWindow.TitleBar.RightInset})");
            ctx.Expect(Math.Abs(window.RootHost.ActualWidth - 420) < 1.5 && Math.Abs(window.RootHost.ActualHeight - 300) < 1.5,
                $"scenes.title-bar: the content of '{title}' should have the size that the app gives it ({window.RootHost.ActualWidth} x {window.RootHost.ActualHeight})");
            ctx.Expect(At(window, 200, 12) == (room > 0 ? HTCAPTION : HTCLIENT), $"scenes.title-bar: the top of '{title}' ({At(window, 200, 12)})");
            window.Close();
            await Task.Delay(300);
        }

        // A control where the bar would be takes its clicks, and what is beside it moves the window.
        main.Activate();
        await Task.Delay(300);
        using var mouse = ctx.TakeMouse();
        if (mouse is null) return;
        var top = ctx.All().OfType<Button>().First(b => b.Content as string == "At the top" || (b.Content as TextBlock)?.Text == "At the top");
        var place = ctx.BoundsOf(top);
        ctx.Expect(place.Top < 20, $"scenes.title-bar: the button should be at the top ({place})");
        await mouse.MoveAsync(new(place.Left + 10, place.Top + 8));
        await mouse.LeftAsync(down: true);
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Pressed 1", "scenes.title-bar: a button at the top should take a click");
        var was = main.AppWindow.Position;
        var start = new Windows.Foundation.Point(place.Right + 150, 12);
        await mouse.MoveAsync(start);
        await mouse.LeftAsync(down: true);
        for (var i = 1; i <= 4; i++)
            await mouse.MoveAsync(new(start.X + 8 * i - (main.AppWindow.Position.X - was.X) / Scale(main), start.Y + 8 * i - (main.AppWindow.Position.Y - was.Y) / Scale(main)));
        await mouse.LeftAsync(down: false);
        ctx.Expect(main.AppWindow.Position.X > was.X && main.AppWindow.Position.Y > was.Y, $"scenes.title-bar: the top edge should move the window ({main.MoveReport})");
        main.AppWindow.Move(was);
        await Task.Delay(700); // the next press is no double click with this one
        await mouse.MoveAsync(start);
        for (var i = 0; i < 2; i++) { await mouse.LeftAsync(down: true); await mouse.LeftAsync(down: false); }
        await Task.Delay(600);
        var presenter = (Microsoft.UI.Windowing.OverlappedPresenter)main.AppWindow.Presenter;
        ctx.Expect(presenter.State == Microsoft.UI.Windowing.OverlappedPresenterState.Maximized, $"scenes.title-bar: a double click there should maximize it ({presenter.State})");
        presenter.Restore();
        await Task.Delay(300);
    }

    /// <summary>GridCellsDemoView: grid.cells.</summary>
    private static async Task CheckGridCellsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("gridcells");
        Windows.Foundation.Rect Of(string id) => Identified(ctx, id) is { } view ? ctx.BoundsOf(view) : default;
        // From the left and top of the grid. Its columns are 100, 80 and 120 wide, 10 apart.
        void At(string id, double x, double y, double width, string what)
        {
            var (from, at) = (Of("a1"), Of(id));
            ctx.Expect(Math.Abs(at.X - from.X - x) <= 1 && Math.Abs(at.Y - from.Y - y) <= 1 && Math.Abs(at.Width - width) <= 1,
                $"grid.cells: {what} should be {width} wide at {x},{y}, not {at.Width:0.#} at {at.X - from.X:0.#},{at.Y - from.Y:0.#}");
        }
        At("b1", 110, 0, 80, "the widest of its column");
        At("c1", 260, 40, 60, "a cell with an anchor of its own");
        At("a2", 30, 70, 40, "one with its anchor in the middle");
        At("b2", 160, 70, 30, "a cell of a column that is aligned at its end");
        At("a3", 140, 100, 50, "a cell over two columns, at their end,");
        At("c3", 200, 100, 20, "the cell after it");
        At("line", 0, 130, 320, "a line that asks for no width");
        ctx.Expect(Math.Abs(Of("wide").Width - 260) <= 1 && Math.Abs(Of("wide").X - Of("f1").X - 60) <= 1, $"grid.cells: a cell that takes what it gets should have two columns ({Of("wide")})");
        await ctx.InvokeButtonAsync("One column");
        await Task.Delay(300);
        At("a3", 50, 100, 50, "the cell, once it has one column,");
        At("c3", 170, 100, 20, "and the one after it");
    }

    /// <summary>RowLooksDemoView: lists.row-looks and table.looks.</summary>
    private static async Task CheckRowLooksAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("rowlooks");
        static T? Around<T>(DependencyObject? view) where T : class
        {
            for (; view is not null; view = VisualTreeHelper.GetParent(view)) if (view is T found) return found;
            return null;
        }
        // The surface of a row, and its color: "" is none, "tint" the one of every other row.
        FrameworkElement? Row(string text) => (FrameworkElement?)Around<TepListRow>(ctx.TextBlockWith(text)) ?? Around<Button>(ctx.TextBlockWith(text));
        string Color(Brush? brush) => brush is not SolidColorBrush { Color: var c, Opacity: var o } || c.A * o == 0 ? "" : c.A * o < 40 ? "tint" : $"{c.R > c.G}";
        string ColorOf(string text) => Color(Row(text) switch { TepListRow row => row.Background, Button button => button.Background, _ => null });
        string Colors() => string.Join(",", Enumerable.Range(1, 6).Select(i => ColorOf($"Plain {i}")));

        ctx.Expect(Colors() == ",tint,,tint,,True", $"lists.row-looks: every other row should have a tint, and the last its own color ({Colors()})");
        for (var i = 1; i <= 6; i++)
            ctx.Expect(Row($"Plain {i}") is { } row && Math.Abs(row.ActualHeight - 46) <= 1, $"lists.row-looks: row {i} should be 48 high with its margin ({Row($"Plain {i}")?.ActualHeight})");
        Windows.Foundation.Rect At(string text) => ctx.BoundsOf(ctx.TextBlockWith(text)!);
        ctx.Expect(Math.Abs(At("Plain 1").X - At("Plain 2").X) <= 1 && Math.Abs(At("Plain 1").X - At("Plain 4").X) <= 1, $"lists.row-looks: the texts of rows should be level ({At("Plain 1").X}, {At("Plain 2").X}, {At("Plain 4").X})");
        if (Row("Plain 4") is { } last)
        {
            var above = At("Two").Y - ctx.BoundsOf(last).Bottom;
            ctx.Expect(Math.Abs(above - 31) <= 2, $"lists.row-looks: the second section should be 30 below the first ({above:0.#})");
        }

        ctx.Expect((ColorOf("Chosen 0"), ColorOf("Chosen 1"), ColorOf("Chosen 2")) == ("", "tint", "False"), $"lists.row-looks: the selected row and the green one should have a color ({ColorOf("Chosen 0")}, {ColorOf("Chosen 1")}, {ColorOf("Chosen 2")})");
        var apart = ctx.BoundsOf(Row("Chosen 1")!).Y - ctx.BoundsOf(Row("Chosen 0")!).Bottom;
        ctx.Expect(Math.Abs(apart - 10) <= 1, $"lists.row-looks: rows should be 10 apart ({apart:0.#})");
        (FrameworkElementAutomationPeer.CreatePeerForElement(Row("Chosen 2")!).GetPattern(PatternInterface.SelectionItem) as ISelectionItemProvider)?.Select();
        await Task.Delay(300);
        ctx.Expect((ColorOf("Chosen 1"), ColorOf("Chosen 2")) == ("", "False"), "lists.row-looks: a row's own color should stay when it is selected");
        ctx.Expect(FrameworkElementAutomationPeer.CreatePeerForElement(Row("Plain 1")!) is { } plain && !plain.IsControlElement() && plain.GetPattern(PatternInterface.SelectionItem) is null,
            "lists.row-looks: a text with a surface should be no row to select");

        // table.looks
        string Cell(string text) => Color(Around<TepTapGestureHost>(ctx.TextBlockWith(text))?.Background);
        ctx.Expect((Cell("color 0"), Cell("color 1"), Cell("color 2"), Cell("color 3")) == ("", "tint", "", "tint"), $"table.looks: every other row should have a tint ({Cell("color 0")}, {Cell("color 1")}, {Cell("color 2")}, {Cell("color 3")})");
        ctx.Expect(ctx.Find<TextBlock>(x => x.Text == "Color") is not { ActualHeight: > 0 } hidden || ctx.BoundsOf(hidden).Height == 0 || Around<Grid>(hidden) is null || !IsShown(hidden), "table.looks: the titles should be hidden");
        ctx.Expect(IsShown(ctx.TextBlockWith("Usual")), "table.looks: the other table should have its title");
        ctx.Expect(Bordered("color 0") && !Bordered("Usual"), "table.looks: only the first table should have a border");

        await ctx.InvokeButtonAsync("Alternate");
        await Task.Delay(300);
        ctx.Expect(Colors() == ",,,,,True", $"lists.row-looks: without alternation only the last should have a color ({Colors()})");

        static bool IsShown(DependencyObject? view)
        {
            if (view is null) return false;
            for (; view is not null; view = VisualTreeHelper.GetParent(view)) if (view is UIElement { Visibility: Visibility.Collapsed }) return false;
            return true;
        }
        bool Bordered(string text)
        {
            for (DependencyObject? view = ctx.TextBlockWith(text); view is not null and not ScrollViewer { Content: not StackPanel }; view = VisualTreeHelper.GetParent(view))
                if (view is Grid { BorderThickness.Top: 1, CornerRadius.TopLeft: 4 }) return true;
            return false;
        }
    }

    /// <summary>ReadingOrderDemoView: a11y.order and a11y.focus.</summary>
    private static async Task CheckReadingOrderAsync(HarnessContext ctx)
    {
        // a11y.order: what a screen reader goes through, element by element.
        List<string> Read()
        {
            var names = new List<string>();
            void Walk(AutomationPeer peer)
            {
                if (peer.IsControlElement() && peer.GetName() is { Length: > 0 } name) names.Add(name);
                foreach (var child in peer.GetChildren() ?? []) Walk(child);
            }
            // Views without an element of their own are gone through as if what is in them were in their place.
            void Enter(DependencyObject view)
            {
                if (view is UIElement element && FrameworkElementAutomationPeer.CreatePeerForElement(element) is { } peer) Walk(peer);
                else for (var i = 0; i < VisualTreeHelper.GetChildrenCount(view); i++) Enter(VisualTreeHelper.GetChild(view, i));
            }
            Enter(ctx.Root);
            return names;
        }
        var read = Read();
        var order = string.Join(", ", read.TakeWhile(name => !name.StartsWith("Focus:", StringComparison.Ordinal)));
        ctx.Expect(order.EndsWith("First, Second, Third, Inner first, Inner last, Last, Above, Below", StringComparison.Ordinal), $"a11y.order: views of a higher priority should be read first ({order})");
        ctx.Expect(read.Distinct().Count() == read.Count, $"a11y.order: each should be read once ({string.Join(", ", read)})");

        // a11y.focus: without a screen reader nothing gets the focus.
        async Task<UIElement?> After(string button)
        {
            await ctx.InvokeButtonAsync(button);
            await Task.Delay(400);
            return Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot) as UIElement;
        }
        void Set(TepAccessibilitySettings settings)
        {
            TepWinUIApplication.ReadAccessibility = () => settings;
            TepWinUIApplication.SyncAccessibility();
        }
        try
        {
            Set(TepAccessibilitySettings.None);
            var before = Microsoft.UI.Xaml.Input.FocusManager.GetFocusedElement(ctx.Root.XamlRoot);
            ctx.Expect(ReferenceEquals(await After("To note"), before), "a11y.focus: without a screen reader the focus should stay");
            ctx.ExpectText("Focus: none false");

            Set(TepAccessibilitySettings.ScreenReader);
            var note = await After("To note");
            ctx.Expect(note is TextBlock { Text: "A note" }, $"a11y.focus: the text should have the focus ({note?.GetType().Name ?? "nothing"})");
            ctx.ExpectText("Focus: note false");
            var row = await After("To row");
            ctx.Expect(row is TextBlock { Text: "In the row" }, $"a11y.focus: the first text of a row should have the focus ({row?.GetType().Name ?? "nothing"})");
            ctx.Expect(note is { IsTabStop: false }, "a11y.focus: a text that had the focus should be no stop for Tab");
            ctx.ExpectText("Focus: row false");
            var field = await After("To name");
            ctx.Expect(field is TextBox, $"a11y.focus: the text field should have the focus ({field?.GetType().Name ?? "nothing"})");
            ctx.ExpectText("Focus: name false");
            ctx.Expect(await After("Nowhere") is not TextBox, "a11y.focus: the text field should give up the focus");
            ctx.ExpectText("Focus: none false");
            var late = await After("Add late");
            ctx.Expect(late is TextBlock { Text: "Late" }, $"a11y.focus: a text that has just come should have the focus ({late?.GetType().Name ?? "nothing"})");
            ctx.ExpectText("Focus: none true");
            // The person moves on, and the app hears of it.
            ctx.Find<TextBox>(_ => true)?.Focus(FocusState.Keyboard);
            await Task.Delay(400);
            ctx.ExpectText("Focus: name false");
        }
        finally
        {
            TepWinUIApplication.ReadAccessibility = TepWinUIApplication.ReadSystemAccessibility;
            TepWinUIApplication.SyncAccessibility();
        }
    }

    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_viewplaces_session();

    /// <summary>containers.view-places: two views in any place for views are both shown.</summary>
    private static async Task CheckViewPlacesAsync(HarnessContext ctx)
    {
        var (places, missing) = (0, new List<string>());
        for (; places < 60; places++)
        {
            await Task.Delay(150);
            string Name() => ctx.All().OfType<TextBlock>().Select(t => t.Text).FirstOrDefault(t => t.StartsWith("In: "))?[4..] ?? "?";
            if (Name() == "nothing more") break;
            bool Shows(string text) => ctx.AllIncludingPopups().OfType<TextBlock>().Any(t => t.ActualWidth > 0 && t.ActualHeight > 0 && t.Text.Split(' ', '\n').Contains(text));
            for (var i = 0; i < 30 && !(Shows("A") && Shows("B")); i++) await Task.Delay(50);
            foreach (var text in new[] { "A", "B" })
                if (!Shows(text)) missing.Add($"{text} of {Name()}");
            if (missing.Count > 0 && missing[^1].EndsWith(Name())) await ctx.CaptureAsync("missing-" + Name().Replace(' ', '-'));
            await ctx.InvokeButtonAsync("Next place");
        }
        ctx.Expect(places == 42, $"containers.view-places: all places should have been shown, not {places}");
        ctx.Expect(missing.Count == 0, $"containers.view-places: these should be shown: {string.Join(", ", missing)}");
    }

    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_textlines_session();
    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_everydaylists_session();
    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_everydaynav_session();
    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_everydaycontrols_session();
    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_everydayforms_session();

    private static async Task CheckEverydayAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        await ctx.CaptureAsync("everyday");
        TextBlock? Text(string text) => ctx.All().OfType<TextBlock>().FirstOrDefault(t => t.Text == text && t.ActualHeight > 0);
        Windows.Foundation.Rect At(string text) => Text(text) is { } found ? ctx.BoundsOf(found) : Windows.Foundation.Rect.Empty;
        bool IsSecondary(string text) => Text(text)?.Foreground is SolidColorBrush shown && Text("Details")?.Foreground is SolidColorBrush usual && shown.Color != usual.Color;
        if (!At("Airplane Mode").IsEmpty)
        {
            // everyday.form-link: a link with a badge is a card as the one above it, and a word is written as its value.
            var (link, value, above) = (At("Wi-Fi"), At("Home"), ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains("Details") == true));
            var card = ctx.Find<Button>(b => VisualTreeDump.TextOf(b)?.Contains("Wi-Fi") == true);
            ctx.Expect(above is not null && card is not null && Math.Abs(card.ActualWidth - above.ActualWidth) <= 1 && Math.Abs(ctx.BoundsOf(card).Left - ctx.BoundsOf(above).Left) <= 1,
                $"everyday.form-link: a link with a badge should be as wide as one without, {above?.ActualWidth}, not {card?.ActualWidth}");
            ctx.Expect(!value.IsEmpty && IsSecondary("Home") && value.Right < ctx.Root.ActualWidth - 40 && value.Left > link.Right, $"everyday.form-link: 'Home' should be before the arrow, in secondary color, not at {value}");
            // everyday.badge-row: the text of a row with a badge is at its start.
            ctx.Expect(Math.Abs(At("Three").Left - At("Title").Left) <= 1, $"everyday.badge-row: the row's text should start at {At("Title").Left:F0}, not {At("Three").Left:F0}");
        }
        // everyday.editor: an editor is as wide as its frame, and as high.
        if (ctx.Find<TextBox>(t => t.Text == "Some text to edit") is { } editor)
            ctx.Expect(editor.ActualWidth > 340 && Math.Abs(editor.ActualHeight - 50) <= 1, $"everyday.editor: it should fill 358 x 50, not {editor.ActualWidth:F0} x {editor.ActualHeight:F0}");
        // everyday.section-gap: a section without a header is further from the one before than a row from the next.
        if (!At("No separator").IsEmpty)
        {
            var (between, rows) = (At("No separator").Top - At("A longer description of this row that needs more than one line to be read").Bottom, At("Item 2").Top - At("Item 1").Bottom);
            ctx.Expect(between > rows + 8, $"everyday.section-gap: a section without a header should have more room above it than a row, {rows:F0}, not {between:F0}");
        }
        if (ctx.Find<ScrollViewer>(s => s.ScrollableHeight > 1) is { } scroller)
        {
            scroller.ChangeView(null, scroller.ScrollableHeight, null, disableAnimation: true);
            await Task.Delay(400);
            await ctx.CaptureAsync("lower");
        }
    }

    /// <summary>layout.page-height: a Spacer stretches in a page of a navigation, in one pushed on it, and in one of a tab.</summary>
    private static async Task CheckEverydayPagesAsync(HarnessContext ctx)
    {
        void Stretches(string page)
        {
            Windows.Foundation.Rect Box(string id) => Identified(ctx, id) is { } view ? ctx.BoundsOf(view) : Windows.Foundation.Rect.Empty;
            var (above, below) = (Box(page + " above"), Box(page + " below"));
            ctx.Expect(above.Top < 160 && below.Bottom > ctx.Root.ActualHeight - 60,
                $"layout.page-height: the {page}'s first line should be at the top and its last at the bottom of {ctx.Root.ActualHeight:F0}, not at {above.Top:F0} and {below.Bottom:F0}");
        }
        await Task.Delay(500);
        await ctx.CaptureAsync("page");
        Stretches("page");
        await ctx.SelectNavigationItemAsync("Search");
        await Task.Delay(500);
        await ctx.CaptureAsync("tab");
        Stretches("tab");
        await ctx.SelectNavigationItemAsync("Home");
        await Task.Delay(300);
        Stretches("page");
    }

    /// <summary>layout.text-line: views of a row or a grid's row stand on their first or last line of text.</summary>
    private static async Task CheckTextLinesAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("initial");
        Windows.Foundation.Rect Box(string id) => Identified(ctx, id) is { } view ? ctx.BoundsOf(view) : Windows.Foundation.Rect.Empty;
        // Where the first or last line of a view's text stands, from the top of the window.
        double Line(string id, bool last = false)
        {
            if (Identified(ctx, id) is not { } view) return double.NaN;
            var lines = VisualTreeDump.Walk(view).Prepend(view).OfType<TextBlock>().Where(t => t.ActualHeight > 0 && t.Text.Length > 0).Distinct().Select(text =>
            {
                var top = text.TransformToVisual(ctx.Root).TransformPoint(default).Y + text.BaselineOffset;
                var rows = text.Text.Split('\n', '\r').Length;
                return last ? top + text.ActualHeight * (rows - 1) / rows : top;
            }).ToList();
            return lines.Count == 0 ? double.NaN : last ? lines.Max() : lines.Min();
        }
        void Same(string id, string other, bool last = false) => ctx.Expect(Math.Abs(Line(id, last) - Line(other, last)) <= 1,
            $"layout.text-line: '{id}' should stand on the line of '{other}', {Line(other, last):F1}, not {Line(id, last):F1}");
        foreach (var id in new[] { "small", "framed", "button", "stack", "lines" }) Same(id, "big");
        var (icon, box) = (Box("icon"), Box("box"));
        ctx.Expect(Math.Abs(box.Bottom - Line("big")) <= 1, $"layout.text-line: a view without text should stand on the line with its lower edge, {Line("big"):F1}, not {box.Bottom:F1}");
        ctx.Expect(icon.Top + icon.Height / 2 is var middle && middle < Line("big") - 2 && middle > Line("big") - 9, $"layout.text-line: an icon's middle should be as high as a capital's, above {Line("big"):F1}, not at {middle:F1}");
        foreach (var id in new[] { "last small", "last stack", "last lines" }) Same(id, "last big", last: true);
        Same("high lines", "high big");
        var (high, tall) = (Box("high"), Box("high lines"));
        ctx.Expect(!high.IsEmpty && tall.Bottom <= high.Bottom + 1 && Box("high big").Top >= high.Top - 1, $"layout.text-line: a row in a frame should stay inside, {high}, not {tall}");
        Same("cell lines", "cell big");
        ctx.Expect(Box("cell next").Top >= Box("cell lines").Bottom - 1, "layout.text-line: a grid's row should be as high as its lowest and highest view need");
        ctx.Expect(Math.Abs(Box("bottom big").Bottom - Box("bottom small").Bottom) <= 1, "layout.text-line: a row with an alignment of its own keeps it");

        // text.truncation: the end stays when the start is cut, and both stay when the middle is. A screen reader hears all of it.
        foreach (var (id, start, end) in new[] { ("cut head", "\u2026", "there"), ("cut middle", "It", "there"), ("cut none", "Fits", "Fits") })
        {
            var text = Identified(ctx, id) is { } view ? VisualTreeDump.Walk(view).Prepend(view).OfType<TextBlock>().FirstOrDefault(t => t.ActualHeight > 0) : null;
            ctx.Expect(text is not null && text.Text.StartsWith(start) && text.Text.EndsWith(end) && text.Text.Contains('\u2026') == (id != "cut none") && text.ActualWidth <= 111,
                $"text.truncation: '{id}' should start with '{start}' and end with '{end}' within 110, not '{text?.Text}' ({text?.ActualWidth:F0})");
            if (text is not null && id != "cut none")
                ctx.Expect(FrameworkElementAutomationPeer.CreatePeerForElement(text).GetName() == "It starts here and ends there", $"text.truncation: a screen reader should hear the whole text of '{id}', not '{FrameworkElementAutomationPeer.CreatePeerForElement(text).GetName()}'");
        }
    }

    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_textlayouts_session();

    /// <summary>layout.everyday: text, rows, grids and symbols as on iOS 27.</summary>
    private static async Task CheckTextLayoutsAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("initial");
        // symbols.resizable: one fits into 50 x 30, the other fills it and is cut.
        var symbols = ctx.All().OfType<Viewbox>().Where(v => VisualTreeDump.Walk(v).Any(x => x is FontIcon)).Select(v => ctx.BoundsOf(v)).ToList();
        ctx.Expect(symbols.Count == 2 && Math.Abs(symbols[0].Height - 30) <= 1 && Math.Abs(symbols[0].Width - 30) <= 1 && Math.Abs(symbols[1].Width - 50) <= 1,
            $"symbols.resizable: a symbol should be 30 high in the first place and 50 wide in the second ({string.Join("; ", symbols)})");
    }

    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_severalviews_session();

    /// <summary>containers.several-views and controls.stepper-bounds: each view is there, and a stepper without bounds has none.</summary>
    private static async Task CheckSeveralViewsAsync(HarnessContext ctx)
    {
        await Task.Delay(500);
        await ctx.CaptureAsync("open");
        Windows.Foundation.Rect At(string text) =>
            ctx.All().OfType<TextBlock>().FirstOrDefault(t => t.Text == text && t.ActualHeight > 0) is { } found
                ? found.TransformToVisual(null).TransformBounds(new(0, 0, found.ActualWidth, found.ActualHeight)) : Windows.Foundation.Rect.Empty;
        void Below(params string[] texts)
        {
            foreach (var text in texts) ctx.Expect(!At(text).IsEmpty, $"containers.several-views: '{text}' should be there");
            foreach (var (upper, lower) in texts.Zip(texts.Skip(1)))
                ctx.Expect(At(upper).IsEmpty || At(lower).IsEmpty || At(lower).Top >= At(upper).Bottom - 1, $"containers.several-views: '{lower}' should be below '{upper}', {At(upper)}, not at {At(lower)}");
        }
        Below("scrolled 1", "scrolled 2");
        Below("page 1", "page 2");
        Below("listed 1", "listed 2", "listed 3", "after the group");
        Below("repeated 1", "repeated 2", "repeated 3");
        Below("outer 1", "inner 1", "inner 2", "outer 2", "boxed 1", "boxed 2");
        ctx.Expect(Math.Abs(At("repeated 1").Left - At("repeated 3").Left) <= 1, "containers.several-views: the views of a group should start at one edge");

        NumberBox? Field(string id) => Identified(ctx, id) is { } view ? VisualTreeDump.Walk(view).Prepend(view).OfType<NumberBox>().FirstOrDefault() : null;
        foreach (var (id, value) in new[] { ("free", 3.0), ("low", -5.0), ("bounded", 2.0) })
            ctx.Expect(Field(id)?.Value == value, $"controls.stepper-bounds: the field of '{id}' should say {value}, not {Field(id)?.Value}");
        async Task Set(string id, double value, string text)
        {
            if (Field(id) is { } field) field.Value = value;
            await ctx.ExpectSoonAsync(text, $"controls.stepper-bounds: '{id}' set to {value} should say '{text}'");
        }
        await Set("free", 250, "Count: 250");
        await Set("free", -40, "Count: -40");
        await Set("bounded", 9, "Bounded: 3");

        foreach (var left in new[] { 2, 1 })
        {
            await ctx.InvokeButtonAsync("Fewer");
            await Task.Delay(400);
            ctx.Expect(!At("repeated 1").IsEmpty && At($"repeated {left + 1}").IsEmpty, $"containers.several-views: {left} of the group's views should be left");
        }
        await ctx.InvokeButtonAsync("Sheet");
        await Task.Delay(800);
        ctx.Expect(ctx.PopupHasText("sheet 1") && ctx.PopupHasText("sheet 2"), "containers.several-views: a sheet should show both of its views");
        await ctx.CaptureAsync("sheet");
    }

    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_modifierorder_session();

    /// <summary>What iOS 27 draws in each cell: the color of every sixth point from 3, 12 on, and a dot near an edge or for a mixed one.</summary>
    private static readonly string[] _modifierOrders =
    {
        "wwwwwwwwwwwwww./www.........ww./www.yyyyyy..ww./www.ybbbbby.ww./www.ybbbbby.ww./www.ybbbbby.ww./www.ybbbbby.ww./www.ybbbbby.ww./www..yyyyy..ww./www.........ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwww..y..wwww./wwww.......www./wwww..bbb..www./wwwwy.bbb.ywww./wwww..bbb..www./wwww.......www./wwwww..y..wwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwww.....wwww./wwww..www..www./www..bbbbb.www./www.wbbbbbw.ww./www.wbbbbbw.ww./www.wbbbbbw.ww./www..bbbbb.www./wwww..www..www./wwwwww...wwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwyyyy.wwww./wwwwwy......ww./wwwwwy.bb.b.ww./wwwwwy.bb.b.ww./wwwww.....b.ww./wwwwww.bbbb.ww./wwwwww......ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "ww...........w./ww...........w./ww..yyyyyyy..w./ww..ybbbbby..w./ww..ybbbbby..w./ww..ybbbbby..w./ww..ybbbbby..w./ww..ybbbbby..w./ww..yyyyyyy..w./ww...........w./ww...........w./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./www.rrrrrrr.ww./www.........ww./www.........ww./www.........ww./www.........ww./www.........ww./www.........ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwww..wwwwwww./www.........ww./www..bbb....ww./www..bbbbb..ww./www.y..bbb..ww./www.........ww./wwwwwwww..wwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwww...wwwwwww./wwww....wwwwww./www..b....w.ww./www..bbb....ww./ww...bbbbb...w./www....bbb..ww./www.........ww./wwwwwww....www./wwwwwwww...www./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./ww...........w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./ww...........w./ww..yyyy.bb..w./ww..yyyy.bb..w./ww..yyyy.bb..w./ww..yyyy.....w./ww..yyyyyyy..w./ww..yyyyyyy..w./ww...........w./ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./ww...........w./ww.wwwwwwwww.w./ww.wwwwwwwww.w./ww.wwwwwwwww.w./ww.wwwwwwwww.w./ww.......www.w./ww.yy.bbbwww.w./ww.yy.bbbwww.w./ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./ww.yyyyyyyyy.w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./ww...yyyyy...w./w..bbbb.rrrr.../w..bbbb.rrrr.../w..bbbb.rrrr.../w..bbbb.rrrr.../w............../ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./w.yyyyyyyyyyy../w..bbbbbbbbb.../w..bbbbbbbbb.../w..bbbbbbbbb.../w..bbbbbbbbb.../w..bbbbb......./w..bbbbb.rr..../w............../w............../wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwww.....wwww./wwww.......www./www..bbbb...ww./www..bbbbb..ww./www..bbbbb..ww./www..bbbbb..ww./www...bbb...ww./wwww.......www./wwwww.....wwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./www.........ww./www.yy...yy.ww./www.y.bbb.y.ww./www..bbbbb..ww./www..bbbbb..ww./www..bbbbb..ww./www.y.bbb.y.ww./www.yy...yy.ww./www.........ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwbbbbbwwww./wwwwwbbb.bwwww./wwwwwbbb.bwwww./wwwwwb...bwwww./wwwwwbbbbbwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwww...wwwww./wwww.......www./wwww...b...www./www...bbb...ww./www..bbbbb..ww./www...bbb...ww./wwww...b...www./wwww.......www./wwwwww...wwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./ww...........w./ww...........w./ww.ryyyyyy.r.w./ww.ryyyyyyyr.w./ww.ryyyyyyyr.w./ww.ryyyyyyyr.w./ww.r.yyyyy.r.w./ww..rrrrrrr..w./ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./ww...........w./ww.yy.bbbbb..w./ww.yy.bbbbb..w./ww....bbbbb..w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww..bbbbbbb..w./ww...........w./ww...........w./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "ww...........w./ww.......yyy.w./ww..bbbb.yyy.w./ww..bbbb.yyy.w./ww..bbbb.yyy.w./ww..bbbb.yyy.w./ww.......yyy.w./ww.yyyyyyyyy.w./ww.yyyyyyyyy.w./ww.yyyyyyyyy.w./ww...........w./wwwwwwwwwwwwww.",
        "w.wwwwwwwwwww../w.wwwwwwwwwww../w............../w..bbbbbbbbb.../w..bbbbbbbbb.../w..bbbbbbbbb.../w..bbbbbbbbb.../w..bbbbbbbbb.../w............../w.wwwwwwwwwww../w.wwwwwwwwwww../w..............",
        "www.........ww./www.........ww./www.bbbbbbb.ww./www.yyyyyyy.ww./www.yyyyyyy.ww./www.yyyyyyy.ww./www.yyyyyyy.ww./www.yyyyyyy.ww./www.y.rrryy.ww./www.y....yy.ww./www.........ww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./www.........ww./www..yyyyy..ww./www.ybbbbby.ww./www.ybbbbby.ww./www.ybbbbby.ww./www.ybbbbby.ww./www.ybbbbby.ww./www..yyyyy..ww./www.........ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwyyyyyy.www./wwwwybbbbb.www./wwwwybbbbb.www./wwwwybbbbb.www./wwwwybbbbb.www./wwwwybbbbb.www./wwww.......www./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./www...yyy...ww./www.........ww./www.........ww./wwwy........ww./wwwy........ww./wwwy........ww./www.........ww./www.........ww./www.........ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./ww..........ww./ww.rrryyyyyyww./ww.rbbbbbb.yww./ww.rbbbbbb.yww./ww.ybbbbbb.yww./ww.ybbbbbb.yww./ww.ybbbbbb.yww./ww.yyyyyyyyyww./ww..........ww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
        "wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwww.......www./wwww.......www./wwww.......www./wwww...r...www./wwww.......www./wwww.......www./wwww.......www./wwwwwwwwwwwwww./wwwwwwwwwwwwww./wwwwwwwwwwwwww.",
    };

    /// <summary>decor.order: frame, padding, border, corners, turns, shadow and opacity in many orders look as on iOS.</summary>
    private static async Task CheckModifierOrderAsync(HarnessContext ctx)
    {
        await Task.Delay(300);
        await ctx.CaptureAsync("initial");
        if (Identified(ctx, "page") is not { } page || ctx.Window.Content is not FrameworkElement window) { ctx.Expect(false, "decor.order: there should be a page"); return; }
        var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
        await bitmap.RenderAsync(window);
        var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
        var (corner, scale) = (page.TransformToVisual(window).TransformPoint(default), window.XamlRoot.RasterizationScale);
        char ColorAt(double x, double y)
        {
            var at = ((int)((corner.Y + y) * scale) * bitmap.PixelWidth + (int)((corner.X + x) * scale)) * 4;
            var (blue, green, red) = (pixels[at], pixels[at + 1], pixels[at + 2]);
            return red > 235 && green > 235 && blue > 235 ? 'w' : red < 40 && green < 40 && blue < 40 ? 'k' : blue > 180 && red < 110 ? 'b'
                : red > 200 && green > 170 && blue < 110 ? 'y' : red > 200 && green < 120 && blue < 120 ? 'r' : '?';
        }
        for (var cell = 0; cell < _modifierOrders.Length; cell++)
        {
            var (rows, left, top) = (_modifierOrders[cell].Split('/'), 2 + cell % 4 * 92, 10 + cell / 4 * 86);
            var wrong = new List<string>();
            for (var y = 0; y < rows.Length; y++)
                for (var x = 0; x < rows[y].Length; x++)
                    if (rows[y][x] != '.' && ColorAt(left + 3 + x * 6, top + 12 + y * 6) is var seen && seen != rows[y][x]) wrong.Add($"{3 + x * 6},{12 + y * 6} is {seen}, not {rows[y][x]}");
            ctx.Expect(wrong.Count == 0, $"decor.order: {wrong.Count} places in cell {cell + 1} differ from iOS: {string.Join("; ", wrong.Take(6))}");
        }
        // Too narrow for those points: in the 20th what is moved out of a stack reaches into the padding, up to the clipping.
        ctx.Expect(ColorAt(2 + 3 * 92 + 18.5, 10 + 4 * 86 + 26) == 'y', "decor.order: clipping after padding should leave what reaches into the padding");
    }

    [DllImport("TepApp")] private static extern ulong tepui_demo_create_winui_chains_session();

    /// <summary>layout.frame.chain and decor.shadow-shape: padding, which can be negative, between a frame and a background is around the frame, and a shadow has the shape of what is drawn.</summary>
    private static async Task CheckChainsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("initial");
        foreach (var (name, width, height) in new[]
        {
            ("color", 80, 90), ("text", 80, 90), ("stack", 80, 90), ("border", 80, 90), ("two", 80, 90), ("least", 80, 90),
            ("side", 60, 50), ("plain", 80, 90), ("inside", 40, 50), ("inside color", 40, 50),
            ("less", 20, 30), ("less text", 20, 30), ("less stack", 20, 30), ("less inside", 40, 50), ("less button", 30, 50), ("rounded", 80, 90),
        })
        {
            var (all, beside, below) = (DrawnAt(ctx, name), DrawnAt(ctx, $"beside {name}"), DrawnAt(ctx, $"below {name}"));
            ctx.Expect(!all.IsEmpty && Math.Abs(beside.Left - all.Left - width) <= 1 && Math.Abs(below.Top - all.Top - height) <= 1,
                $"layout.frame.chain: '{name}' should be {width} x {height}, not {beside.Left - all.Left:F0} x {below.Top - all.Top:F0}");
        }

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "decor.shadow-shape: the window should be in front for the mouse"); return; }
        string At(string id, double x, double y)
        {
            var from = Identified(ctx, id)!.TransformToVisual(ctx.Root).TransformPoint(default);
            var c = mouse.ColorNow(new(from.X + x, from.Y + y));
            return c.R > 200 && c.G > 200 && c.B > 200 ? "white" : c.R > c.B ? "red" : "blue";
        }
        void ExpectColors(string what, string id, params (double X, double Y, string Color)[] places)
        {
            var seen = places.Select(p => At(id, p.X, p.Y)).ToArray();
            ctx.Expect(seen.SequenceEqual(places.Select(p => p.Color)), $"decor.shadow-shape: {what}: {string.Join(", ", places.Zip(seen, (p, s) => $"{p.X},{p.Y} is {s} (not {p.Color})"))}");
        }
        await Task.Delay(300);
        ExpectColors("a color shouldn't paint into its padding", "color", (40, 45, "blue"), (10, 45, "white"), (40, 10, "white"));
        // The square is from 20 to 60, and its shadow from 35 to 75.
        ExpectColors("the shadow of a padded color is that of the color", "shadows", (40, 40, "blue"), (70, 50, "red"), (50, 70, "red"), (70, 25, "white"), (10, 10, "white"));
        ExpectColors("each view of a stack has one", "shadows", (10, 90, "blue"), (10, 140, "red"), (40, 140, "white"), (70, 140, "red"));
        ExpectColors("with a background it is that of the whole", "shadows", (40, 200, "blue"), (70, 210, "white"), (10, 170, "white"));
    }

    /// <summary>scenes.window-direction: a window that goes from right to left has its title at the right and its buttons at the left.</summary>
    private static async Task CheckRightToLeftWindowAsync(HarnessContext ctx)
    {
        var store = new TepWinUIStore();
        var window = new TepWinUIWindow("Title", store, new SentMessages());
        void Show(string direction, string tabs = "") => store.ApplyMutationBatchJson($$"""
            { "abiVersion": 1, "mutations": [
                { "op": "update", "handle": 1, "widget": { "kind": "vstack", "fillMaxWidth": true, "fillMaxHeight": true, "layoutDirection": "{{direction}}"{{tabs}} } }] }
            """);
        store.ApplyMutationBatchJson("""
            { "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vstack", "fillMaxWidth": true, "fillMaxHeight": true, "layoutDirection": "rightToLeft" } },
                { "op": "create", "handle": 2, "widget": { "kind": "button", "text": "Opens" } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }] }
            """);
        // All of it is on the screen, and so is the menu: CI's is 1024 wide.
        window.AppWindow.MoveAndResize(new(40, 40, 900, 600));
        window.Activate();
        await Task.Delay(700);
        var handle = WinRT.Interop.WindowNative.GetWindowHandle(window);
        var page = (FrameworkElement)window.Content;
        var scale = page.XamlRoot.RasterizationScale;
        (double Left, double Right) Across(FrameworkElement view)
        {
            var box = view.TransformToVisual(null).TransformBounds(new(0, 0, view.ActualWidth, view.ActualHeight));
            return (box.Left, box.Right);
        }
        // What Windows finds at a place of the frame, in pixels from its left: 8 and 20 are its buttons to minimize and close it.
        nint At(int fromLeft)
        {
            var (x, y) = (window.AppWindow.Position.X + fromLeft, window.AppWindow.Position.Y + (int)(16 * scale));
            return NativeInput.SendMessageW(handle, 0x0084, 0, (y << 16) | (x & 0xFFFF)); // WM_NCHITTEST
        }
        void ExpectFrame(bool isRightToLeft, string when)
        {
            var (bar, near) = (window.AppWindow.TitleBar, (int)(30 * scale));
            var (left, right) = (At(near), At(window.AppWindow.Size.Width - near));
            ctx.Expect(isRightToLeft ? left == 20 && right != 20 : right == 20 && left != 20,
                $"scenes.window-direction: {when}, the button that closes should be at the {(isRightToLeft ? "left" : "right")}, but {left} is at the left and {right} at the right");
            ctx.Expect(isRightToLeft ? bar.LeftInset > 0 && bar.RightInset == 0 : bar.LeftInset == 0 && bar.RightInset > 0,
                $"scenes.window-direction: {when}, the room for the buttons is {bar.LeftInset} and {bar.RightInset}");
            if (VisualTreeDump.Walk(page).OfType<TextBlock>().FirstOrDefault(t => t.Text == "Title") is { ActualWidth: > 0 } title)
            {
                var (from, to) = Across(title);
                ctx.Expect(isRightToLeft ? page.ActualWidth - to < 80 : from < 80, $"scenes.window-direction: {when}, the title is from {from:F0} to {to:F0} of {page.ActualWidth:F0}");
            }
        }
        var place = window.AppWindow.Position;
        ExpectFrame(true, "from right to left");

        // A menu is a window of its own, and opens where its button is on the screen.
        window.Renderer.TryGetElement(2, out var found);
        if (found is Button button)
        {
            var menu = new MenuFlyout();
            menu.Items.Add(new MenuFlyoutItem { Text = "One" });
            menu.ShowAt(button, new Microsoft.UI.Xaml.Controls.Primitives.FlyoutShowOptions { Placement = Microsoft.UI.Xaml.Controls.Primitives.FlyoutPlacementMode.Bottom });
            await Task.Delay(600);
            var (from, to) = Across(button);
            var middle = window.AppWindow.Position.X + window.AppWindow.Size.Width / 2.0 + ((from + to) / 2 - page.ActualWidth / 2) * scale;
            var shown = new List<string>();
            var isThere = false;
            for (nint at = 0; (at = FindWindowExW(0, at, "Microsoft.UI.Content.PopupWindowSiteBridge", null)) != 0;)
            {
                NativeInput.GetWindowThreadProcessId(at, out var process);
                if (process != Environment.ProcessId || !IsWindowVisible(at)) continue;
                var (left, _, right, _) = TepWindows.Bounds(at);
                shown.Add($"{left} to {right}");
                isThere |= left <= middle && middle <= right;
            }
            ctx.Expect(isThere, $"scenes.window-direction: the menu should be at {middle:F0}, under its button, but it is at {string.Join(", ", shown)}");
            menu.Hide();
        }
        else ctx.Expect(false, "scenes.window-direction: the window should have a button");

        Show("rightToLeft", """, "windowTabs": { "tabs": [{ "key": "a", "title": "First", "isClosable": true }, { "key": "b", "title": "Second", "isClosable": true }], "selected": "a", "canAdd": true, "canMove": true }""");
        await Task.Delay(700);
        ExpectFrame(true, "with tabs");
        var tabs = VisualTreeDump.Walk(page).OfType<TabViewItem>().Select(Across).ToList();
        ctx.Expect(tabs.Count == 2 && tabs[1].Right <= tabs[0].Left + 1 && tabs[1].Left * scale > window.AppWindow.TitleBar.LeftInset,
            $"scenes.window-direction: the first of the tabs should be at the right, and none under the buttons: {string.Join(", ", tabs)}");

        Show("leftToRight");
        await Task.Delay(500);
        ExpectFrame(false, "from left to right again");
        ctx.Expect(window.AppWindow.Position == place, "scenes.window-direction: the window should stay where it is");
        window.Close();
    }

    /// <summary>DirectionsDemoView: layout.direction.</summary>
    private static async Task CheckDirectionsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("initial");
        // The left part is 340 wide at the left, the right one ends where the second begins and goes the other way.
        Windows.Foundation.Rect Of(string text)
        {
            if (ctx.BoundsOfText(text) is { } bounds) return bounds;
            ctx.Expect(false, $"layout.direction: '{text}' should be shown");
            return default;
        }
        var (start, end) = (Of("L first").Left, Of("R first").Right);
        void ExpectMirrored(string what, double left, double right) =>
            ctx.Expect(Math.Abs(left - start - (end - right)) <= 1.5, $"layout.direction: '{what}' is {left - start:F0} from its start, but {end - right:F0} from right to left");
        foreach (var name in new[] { "first", "end", "padded", "offset", "over", "switch", "a" })
        {
            var (l, r) = (Of($"L {name}"), Of($"R {name}"));
            if (name == "end") ExpectMirrored(name, l.Right, r.Left);
            else ExpectMirrored(name, l.Left, r.Right);
        }
        foreach (var name in new[] { "placed", "c", "d" })
        {
            var (l, r) = (Of($"L {name}"), Of($"R {name}"));
            ExpectMirrored(name, (l.Left + l.Right) / 2, (r.Left + r.Right) / 2);
        }
        ctx.Expect(Of("R second").Right < Of("R first").Left && Of("R b").Right < Of("R a").Left, "layout.direction: the first of a row should be at the right");

        var bitmap = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
        await bitmap.RenderAsync(ctx.Root);
        var pixels = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await bitmap.GetPixelsAsync());
        var scale = bitmap.PixelWidth / ctx.Root.ActualSize.X;
        (int B, int R, int A) At(double x, double y)
        {
            var at = (Math.Clamp((int)(y * scale), 0, bitmap.PixelHeight - 1) * bitmap.PixelWidth + Math.Clamp((int)(x * scale), 0, bitmap.PixelWidth - 1)) * 4;
            return (pixels[at], pixels[at + 2], pixels[at + 3]);
        }
        // Pictures stay as they are.
        foreach (var (name, x) in new[] { ("L", Of("L picture").Right), ("R", Of("R picture").Left - 40) })
        {
            var y = (Of($"{name} picture").Top + Of($"{name} picture").Bottom) / 2;
            var (red, blue) = (At(x + 8, y), At(x + 32, y));
            ctx.Expect(red.R > 200 && red.B < 60 && blue.B > 200 && blue.R < 60, $"layout.direction: the picture of '{name}' should have red at the left and blue at the right ({red}, {blue})");
        }
        foreach (var name in new[] { "L", "R" })
        {
            var canvas = ctx.BoundsOf(Identified(ctx, $"{name} canvas")!);
            var (first, rest) = (At(canvas.Left + 4, canvas.Top + 15), At(canvas.Right - 4, canvas.Top + 15));
            ctx.Expect(first.R > 200 && rest.R < 100, $"layout.direction: what the canvas of '{name}' draws at 0 should be at its left ({first}, {rest})");
        }
        // Where the ink of a symbol is, as its columns: '>' has more of it at the left, as its two ends are there and only the tip at the right.
        double Lean(double x, double y)
        {
            double sum = 0, count = 0, least = double.MaxValue, most = 0;
            for (var dx = 5.0; dx < 35; dx += 1 / scale) // not the edge of the text beside it
            {
                var ys = Enumerable.Range(0, (int)(20 * scale)).Select(i => y - 10 + i / scale).Where(v => At(x + dx, v).A > 100).ToList();
                if (ys.Count == 0) continue;
                // How far apart the ends are, there.
                (sum, count) = (sum + dx * (ys[^1] - ys[0]), count + (ys[^1] - ys[0]));
                (least, most) = (Math.Min(least, dx), Math.Max(most, dx));
            }
            return count == 0 ? 0 : sum / count - (least + most) / 2;
        }
        var (lw, rw) = (Of("L way"), Of("R way"));
        var (ly, ry) = ((lw.Top + lw.Bottom) / 2, (rw.Top + rw.Bottom) / 2);
        var leans = new[] { Lean(lw.Right, ly), Lean(lw.Right + 40, ly), Lean(rw.Left - 40, ry), Lean(rw.Left - 80, ry) };
        ctx.Expect(leans[0] < -0.3 && leans[1] < -0.3 && leans[2] > 0.3 && leans[3] < -0.3,
            $"layout.direction: only chevron.forward from right to left should point to the left ({string.Join(", ", leans.Select(l => l.ToString("F1")))})");

        // The shape that clips a view, and a gradient in a text.
        foreach (var name in new[] { "L", "R" })
        {
            var text = Of($"{name} padded");
            var y = (text.Top + text.Bottom) / 2;
            (int B, int R, int A) Past(double fromText, double below = 0) => At(name == "L" ? text.Right + fromText : text.Left - fromText, y + below);
            ctx.Expect(Past(24, -4) is { R: > 200, A: > 200 } && Past(50, 6) is { R: > 200, A: > 200 } && Past(54, -5).A < 100,
                $"layout.direction: the shape that clips a view of '{name}' should be as its other shapes ({Past(24, -4)}, {Past(50, 6)}, {Past(54, -5)})");
            var inked = Enumerable.Range(65, 70).Select(x => (X: x, Is: Past(x))).Where(p => p.Is.A > 200 && p.Is.R + p.Is.B > 150).ToList();
            ctx.Expect(inked.Count > 10 && inked[0].Is.R > inked[0].Is.B + 80 && inked[^1].Is.B > inked[^1].Is.R + 80,
                $"layout.direction: the gradient in a text of '{name}' should start where the text does ({(inked.Count == 0 ? "none" : $"{inked[0]} to {inked[^1]}")})");
        }
        // Mirrored with all else, as in SwiftUI: what turns with the clock turns against it from right to left.
        foreach (var name in new[] { "L", "R" })
        {
            var text = Of($"{name} turned");
            var y = (text.Top + text.Bottom) / 2;
            bool Painted(double fromText, double below = 0) => At(name == "L" ? text.Right + fromText : text.Left - fromText, y + below) is { R: > 200, A: > 200 };
            ctx.Expect(Painted(52, 7) && !Painted(52, -7), $"layout.direction: .rotationEffect of '{name}' should turn its far end down");
            ctx.Expect(Painted(144) && !Painted(124), $"layout.direction: .transformEffect of '{name}' should move away from the text");
            ctx.Expect(Painted(199.7, 9.3) && !Painted(199.7, -9.3), $"layout.direction: .transformEffect of '{name}' should turn about the corner at the start, and its far end down");
            ctx.Expect(Painted(233) && !Painted(266), $"layout.direction: .rotation3DEffect of '{name}' should keep its edge at the start");
        }

        await ctx.InvokeButtonAsync("R opens");
        await Task.Delay(600);
        await ctx.CaptureAsync("sheet");
        double? InSheet(string text) => VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).Where(p => p.Child is not null)
            .SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<TextBlock>().FirstOrDefault(t => t.Text == text) is { } found
            ? found.TransformToVisual(null).TransformBounds(new(0, 0, found.ActualWidth, found.ActualHeight)).Left : null;
        ctx.Expect(InSheet("R two") < InSheet("R one"), $"layout.direction: a sheet goes the way of the view that opens it ({InSheet("R one"):F0}, {InSheet("R two"):F0})");
        // A view turned in depth: from right to left its right edge is the nearer one.
        if (VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).Select(p => p.Child).FirstOrDefault(c => c is not null && VisualTreeDump.Walk(c).OfType<TextBlock>().Any(t => t.Text == "R one")) is { } sheet)
        {
            var shot = new Microsoft.UI.Xaml.Media.Imaging.RenderTargetBitmap();
            await shot.RenderAsync(sheet);
            var inSheet = System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions.ToArray(await shot.GetPixelsAsync());
            var columns = Enumerable.Range(0, shot.PixelWidth).Select(x => Enumerable.Range(0, shot.PixelHeight)
                .Count(row => (row * shot.PixelWidth + x) * 4 is var at && inSheet[at] < 60 && inSheet[at + 1] > 200 && inSheet[at + 2] < 60)).ToList();
            var (first, last) = (columns.FindIndex(c => c > 0), columns.FindLastIndex(c => c > 0));
            ctx.Expect(first >= 0 && last - first > 20 && columns[last - 3] > columns[first + 3] + 5,
                $"layout.direction: .rotation3DEffect from right to left should bring the right edge nearer ({(first < 0 ? 0 : columns[first + 3])} high at the left, {(first < 0 ? 0 : columns[last - 3])} at the right)");
        }
        else ctx.Expect(false, "layout.direction: the sheet to look at wasn't found");
        await ctx.InvokePopupButtonAsync("R closes");
        await Task.Delay(600);

        using var mouse = ctx.TakeMouse();
        if (mouse is null) { ctx.Expect(false, "layout.direction: the harness window is not in the foreground, so the mouse was not used"); return; }
        var dragged = ctx.TepElements().OfType<FrameworkElement>().First(e => AutomationProperties.GetName(e) == "R drag");
        double Middle() => ctx.BoundsOf(dragged) is var b ? (b.Left + b.Right) / 2 : 0;
        var (from, height) = (Middle(), ctx.BoundsOf(dragged).Top + 10);
        await mouse.MoveAsync(new(from, height));
        await mouse.LeftAsync(down: true);
        await mouse.MoveAsync(new(from - 10, height));
        await mouse.MoveAsync(new(from - 60, height));
        await mouse.LeftAsync(down: false);
        await Task.Delay(300);
        // WinUI leaves out the few points before it takes a movement for a drag.
        ctx.Expect(Math.Abs(Middle() - (from - 60)) <= 5, $"layout.direction: a view that is dragged should stay under the pointer (by {Middle() - from:F0}, not -60)");
        var touched = ctx.TepElements().OfType<FrameworkElement>().First(e => AutomationProperties.GetName(e) == "R touch");
        var (touch, inWindow) = (ctx.BoundsOf(touched), touched.TransformToVisual(null).TransformBounds(new(0, 0, touched.ActualWidth, touched.ActualHeight)).Left);
        await mouse.MoveAsync(new(touch.Right - 50, touch.Top + 10));
        await mouse.LeftAsync(down: true);
        await mouse.LeftAsync(down: false);
        await Task.Delay(500);
        var tapped = ctx.Find<TextBlock>(t => t.Text.StartsWith("R tap ", StringComparison.Ordinal))?.Text.Split(' ') ?? [];
        ctx.Expect(tapped is [_, _, "149" or "150" or "151", _, _], $"layout.direction: a place in a view counts from its left: 150, not '{string.Join(' ', tapped)}'");
        ctx.Expect(tapped is [.., var left] && double.TryParse(left, out var at) && Math.Abs(at - inWindow) <= 1.5, $"layout.direction: and so does the view's own in the window: {inWindow:F0}, not '{string.Join(' ', tapped)}'");
    }

    /// <summary>KeptWindowsDemoApp: scenes.kept-frame.</summary>
    private static async Task CheckKeptWindowsAsync(HarnessContext ctx)
    {
        async Task<TepWinUIWindow?> OpenAsync(string name)
        {
            await ctx.InvokeButtonAsync($"Open {name}");
            await Task.Delay(900);
            var opened = TepWinUIApplication.OpenWindows.FirstOrDefault(w => w.AppWindow.Title.StartsWith(name, StringComparison.Ordinal));
            ctx.Expect(opened is not null, $"scenes.kept-frame: '{name}' should open");
            return opened;
        }
        static Windows.Graphics.RectInt32 FrameOf(Window w) => new(w.AppWindow.Position.X, w.AppWindow.Position.Y, w.AppWindow.Size.Width, w.AppWindow.Size.Height);
        static string Text(Windows.Graphics.RectInt32 r) => $"{r.X},{r.Y} {r.Width}x{r.Height}";
        static bool IsMaximized(Window w) => w.AppWindow.Presenter is Microsoft.UI.Windowing.OverlappedPresenter { State: Microsoft.UI.Windowing.OverlappedPresenterState.Maximized };
        // Within a pixel or two: the size is kept in points.
        static bool IsNear(Windows.Graphics.RectInt32 a, Windows.Graphics.RectInt32 b) =>
            Math.Abs(a.X - b.X) <= 2 && Math.Abs(a.Y - b.Y) <= 2 && Math.Abs(a.Width - b.Width) <= 2 && Math.Abs(a.Height - b.Height) <= 2;
        async Task CloseAsync(TepWinUIWindow window)
        {
            PostMessageW(WinRT.Interop.WindowNative.GetWindowHandle(window), 0x0112, 0xF060, 0); // as its close button does
            await Task.Delay(700);
        }
        var work = Microsoft.UI.Windowing.DisplayArea.GetFromWindowId(ctx.Window.AppWindow.Id, Microsoft.UI.Windowing.DisplayAreaFallback.Nearest).WorkArea;
        var left = new Windows.Graphics.RectInt32(work.X + work.Width / 4, work.Y + work.Height / 5, work.Width / 2, work.Height / 2);
        foreach (var name in new[] { "Kept", "Fresh" })
        {
            if (await OpenAsync(name) is not { } first) return;
            var asked = FrameOf(first);
            first.AppWindow.MoveAndResize(left);
            await Task.Delay(100); // closed at once after it is moved
            left = FrameOf(first);
            await CloseAsync(first);
            if (await OpenAsync(name) is not { } second) return;
            var expected = name == "Kept" ? left : asked;
            ctx.Expect(IsNear(FrameOf(second), expected), $"scenes.kept-frame: '{name}' should open again at {Text(expected)}, was {Text(FrameOf(second))}");
            if (name == "Kept")
            {
                (second.AppWindow.Presenter as Microsoft.UI.Windowing.OverlappedPresenter)?.Maximize();
                await Task.Delay(900); // now it is kept without being closed, as when the PC is turned off
                ctx.Expect(IsMaximized(second), "scenes.kept-frame: the window should be maximized for this check");
                var whole = FrameOf(second);
                await CloseAsync(second);
                if (await OpenAsync(name) is not { } third) return;
                ctx.Expect(IsMaximized(third) && IsNear(FrameOf(third), whole), $"scenes.kept-frame: a maximized window should open maximized at {Text(whole)}, was {Text(FrameOf(third))}");
                (third.AppWindow.Presenter as Microsoft.UI.Windowing.OverlappedPresenter)?.Restore();
                await Task.Delay(500);
                ctx.Expect(IsNear(FrameOf(third), left), $"scenes.kept-frame: and go back to {Text(left)}, was {Text(FrameOf(third))}");
                // Off every display, as when the one it was on is gone.
                third.AppWindow.Move(new(work.X + work.Width * 5, work.Y));
                await CloseAsync(third);
                if (await OpenAsync(name) is not { } fourth) return;
                var at = FrameOf(fourth);
                ctx.Expect(at.X >= work.X && at.X + at.Width <= work.X + work.Width && Math.Abs(at.Width - left.Width) <= 2,
                    $"scenes.kept-frame: a window that would be off the displays should open on one ({Text(at)})");
                await CloseAsync(fourth);
            }
            else await CloseAsync(second);
        }

        // The app's first window, whose size the program around it gives.
        ctx.Window.AppWindow.MoveAndResize(left);
        await Task.Delay(900);
        var main = FrameOf(ctx.Window);
        var again = TepWinUIApplication.OpenSessionWindow("Again", tepui_demo_create_winui_kept_windows_session());
        again.SetMinimumSize(300, 200);
        again.ResizeClient(500, 320);
        again.Activate();
        await Task.Delay(900);
        ctx.Expect(IsNear(FrameOf(again), main), $"scenes.kept-frame: the first window should open at {Text(main)}, was {Text(FrameOf(again))}");
        again.ResizeClient(400, 320); // CI's display is 1024 wide, and the first window half of that
        await Task.Delay(200);
        ctx.Expect(FrameOf(again).Width < main.Width, "scenes.kept-frame: once it is open, the program can give it a size");
        again.Close();
        await Task.Delay(500);
        (ctx.Window.AppWindow.Presenter as Microsoft.UI.Windowing.OverlappedPresenter)?.Maximize();
        await Task.Delay(900);
        var all = FrameOf(ctx.Window);
        var large = TepWinUIApplication.OpenSessionWindow("Large", tepui_demo_create_winui_kept_windows_session());
        large.SetMinimumSize(300, 200);
        large.ResizeClient(500, 320);
        large.Activate();
        await Task.Delay(900);
        ctx.Expect(IsMaximized(large) && IsNear(FrameOf(large), all), $"scenes.kept-frame: the first window should open maximized at {Text(all)}, was {Text(FrameOf(large))}");
        large.Close();
    }

    /// <summary>NarrowSplitDemoView: split.narrow.</summary>
    private static async Task CheckNarrowSplitAsync(HarnessContext ctx)
    {
        var texts = new[] { "Work", "Work one", "No folder", "Shows nothing, 0 stars", "Shows Work one, 0 stars", "Shows Work one, 1 stars", "Further" };
        static bool IsShown(DependencyObject? at)
        {
            for (; at is not null; at = VisualTreeHelper.GetParent(at)) if (at is UIElement { Visibility: Visibility.Collapsed } or UIElement { Opacity: 0 }) return false;
            return true;
        }
        // What can be seen in the window: in it, wide enough to read, and not in something hidden.
        string Seen() => string.Join(", ", texts.Where(text => ctx.TextBlockWith(text) is { ActualWidth: > 10 } block && IsShown(block) &&
            ctx.BoundsOf(block) is var at && at.Left >= 0 && at.Right <= ctx.Root.ActualWidth + 1));
        void ExpectSeen(string expected, string why) => ctx.Expect(Seen() == expected, $"split.narrow: {why} ('{Seen()}', not '{expected}')");
        List<Button> Backs() => ctx.All().OfType<Button>().Where(b => b.ActualWidth > 0 && IsShown(b) &&
            (b.Name == "NavigationViewBackButton" || AutomationProperties.GetName(b) == "Back")).ToList();
        async Task BackAsync(string why)
        {
            var backs = Backs();
            ctx.Expect(backs.Count == 1, $"split.narrow: there should be one way back {why} ({backs.Count})");
            if (backs.Count > 0) await ctx.InvokeAsync(backs[0], "Back");
            await Task.Delay(400);
        }
        // A row of a list, as a screen reader chooses it.
        async Task ChooseAsync(string text)
        {
            var row = ctx.TextBlockWith(text) is { } block ? FindAncestor<TepListRow>(block, _ => true) : null;
            var pattern = row is null ? null : FrameworkElementAutomationPeer.CreatePeerForElement(row).GetPattern(PatternInterface.SelectionItem);
            if (pattern is Microsoft.UI.Xaml.Automation.Provider.ISelectionItemProvider item) item.Select();
            else ctx.Expect(false, $"split.narrow: no row '{text}'");
            await Task.Delay(200);
        }
        async Task SizeAsync(double width)
        {
            var scale = ctx.Root.XamlRoot.RasterizationScale;
            ctx.Window.AppWindow.Resize(new((int)(width * scale), (int)(600 * scale)));
            await Task.Delay(500);
        }
        ExpectSeen("Work, No folder, Shows nothing, 0 stars", "a wide window shows all columns");
        await SizeAsync(480);
        ExpectSeen("Work", "a narrow window should start with the sidebar");
        ctx.Expect(Backs().Count == 0, "split.narrow: from which there is no way back");
        await ctx.CaptureAsync("sidebar");
        await ChooseAsync("Work");
        await Task.Delay(400);
        ExpectSeen("Work one", "a choice should show the next column");
        await ctx.CaptureAsync("content");
        await ChooseAsync("Work one");
        await Task.Delay(400);
        ExpectSeen("Shows Work one, 0 stars", "and the one in that the detail");
        await ctx.InvokeButtonAsync("Star");
        await ctx.CaptureAsync("detail");
        await ctx.InvokeButtonAsync("Read on");
        await Task.Delay(300);
        ExpectSeen("Further", "a link should push onto the detail");
        await BackAsync("from the pushed page");
        ExpectSeen("Shows Work one, 1 stars", "Back should take the page off first");

        await SizeAsync(900);
        ExpectSeen("Work, Work one, Shows Work one, 1 stars", "in a wide window all columns should be back, as they were");
        ctx.Expect(Backs().Count == 0, "split.narrow: without a way back");
        await ctx.CaptureAsync("wide");
        await SizeAsync(480);
        ExpectSeen("Shows Work one, 1 stars", "a narrow one should then show the detail");
        await BackAsync("from the detail");
        ExpectSeen("Work one", "Back should show the middle column");
        await ChooseAsync("Work one");
        await Task.Delay(400);
        ExpectSeen("Shows Work one, 1 stars", "where the same row can be chosen again");
        await BackAsync("from the detail again");
        await BackAsync("from the middle column");
        ExpectSeen("Work", "and Back from there the sidebar");
    }

    // What the app got under each name, in order.
    private static readonly List<(string Name, FrameworkElement Control)> HandedControls = new();

    internal static void RegisterNativeControls()
    {
        void Register(string name, Action<FrameworkElement> adjust) => TepWinUINativeControls.Register(name, control =>
        {
            HandedControls.Add((name, control));
            adjust(control);
        });
        Register("own field", c => { if (c is TextBox box) box.MaxLength = 7; });
        Register("own editor", c => c.Tag = "own");
        // Turning it on is the app's doing and not the person's: the view must not hear of it.
        Register("own switch", c => { if (c is ToggleSwitch s) { s.OnContent = "Yes"; s.IsOn = true; } });
        Register("own text", c => { if (c is TextBlock t) t.CharacterSpacing = 200; });
        Register("own row", c => { if (c is Button b) b.Padding = new Thickness(40, 8, 12, 8); }); // TepUI sets it too
    }

    /// <summary>NativeControlsDemoView: native-control.</summary>
    private static async Task CheckNativeControlsAsync(HarnessContext ctx)
    {
        string Kinds() => string.Join(", ", HandedControls.Select(h => $"{h.Name} {h.Control.GetType().Name}").Distinct().Order());
        ctx.Expect(Kinds() == "own editor TextBox, own field TextBox, own row Button, own switch ToggleSwitch, own text TextBlock",
            $"native-control: the app should get the control behind each view, and not what TepUI has put around it ({Kinds()})");
        var field = ctx.Find<TextBox>(b => b.MaxLength == 7);
        ctx.Expect(field is not null, "native-control: what the app sets on the field should stay");
        ctx.Expect(ctx.TextBlockWith("framed")?.CharacterSpacing == 200, "native-control: and on a text in a frame");
        ctx.ExpectText("Beside 0, off");

        double RowPadding() => ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "In a list")?.Padding.Left ?? -1;
        ctx.Expect(RowPadding() == 40, $"native-control: the app comes after TepUI's own look of a row ({RowPadding()})");
        HandedControls.Clear();
        await ctx.InvokeButtonAsync("Beside");
        await Task.Delay(200);
        ctx.ExpectText("Beside 1, off");
        ctx.Expect(Kinds() == "own row Button", $"native-control: a change beside them should leave the others alone, and style the rows of its list again ({Kinds()})");
        ctx.Expect(RowPadding() == 40, $"native-control: and after that the app comes again ({RowPadding()})");

        HandedControls.Clear();
        await ctx.InvokeButtonAsync("Next");
        await Task.Delay(200);
        ctx.Expect(field?.Text == "ab" && field.MaxLength == 7, $"native-control: the field should follow its text and keep what the app set ('{field?.Text}', {field?.MaxLength})");
        ctx.Expect(Kinds() == "own editor TextBox, own field TextBox", $"native-control: the app should get what changed, once more ({Kinds()})");
        ctx.Expect(HandedControls.All(h => h.Name != "own field" || ReferenceEquals(h.Control, field)), "native-control: and it is the same control");
    }

    /// <summary>TepKeptRowsDemoView: a list or form where nothing changed is not gone through, and its rows stay as they are.</summary>
    private static async Task CheckKeptRowsAsync(HarnessContext ctx)
    {
        var rows = new[] { "Labelled", "Pushed", "In a form" };
        string Look() => string.Join("; ", rows.Select(name => ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == name) is { } b
            ? $"{name} {ctx.BoundsOf(b)} {b.HorizontalAlignment} {b.HorizontalContentAlignment}" : $"no {name}"));
        var before = Look();
        ctx.Expect(!before.Contains("no "), $"list.kept-rows: all rows should be shown ({before})");
        // A menu around a tagged view is the row then, with the view in it: one row to tab to and to read.
        foreach (var text in new[] { "Tagged with a menu", "And with actions", "Tagged alone" })
        {
            var stops = 0;
            for (DependencyObject? at = ctx.TextBlockWith(text); at is not null; at = VisualTreeHelper.GetParent(at))
                if (at is Grid { IsTabStop: true }) stops++;
            ctx.Expect(stops == 1, $"list.kept-rows: '{text}' should be one row ({stops} rows, one in the other)");
        }
        var passes = ctx.Renderer!.RowPasses.Lists;
        await ctx.InvokeButtonAsync("Count");
        await Task.Delay(200);
        ctx.ExpectText("Count: 1");
        ctx.Expect(ctx.Renderer.RowPasses.Lists == passes, "list.kept-rows: a change beside the lists should leave their rows alone");
        ctx.Expect(Look() == before, $"list.kept-rows: the rows should stay as they are ({before} -> {Look()})");

        await ctx.InvokeButtonAsync("Stars: 0");
        await Task.Delay(200);
        ctx.ExpectText("Stars: 1");
        ctx.Expect(ctx.Renderer.RowPasses.Lists == passes + 1, "list.kept-rows: a change in a row should go through its list, and that one only");
        ctx.Expect(Look() == before, $"list.kept-rows: the other rows should stay as they are ({before} -> {Look()})");
    }

    /// <summary>TepShortSectionsDemoView: list.lazy-sections.</summary>
    private static async Task CheckShortSectionsAsync(HarnessContext ctx)
    {
        var counts = new[] { 33, 9, 2 }.Concat(Enumerable.Range(0, 17).Select(i => 1 + i % 6)).ToArray();
        List<TextBlock> Rows() => ctx.All().OfType<TextBlock>().Where(t => t.Text.StartsWith("Row ")).ToList();
        double Top(FrameworkElement e) => e.TransformToVisual(ctx.Root).TransformPoint(default).Y;
        var scroller = ctx.All().OfType<ScrollViewer>().First(s => s.ScrollableHeight > 0);
        // Every row that should be between the first and the last in view is there, one below the other.
        void ExpectWhole(string when)
        {
            var shown = Rows().Where(t => Top(t) >= 0 && Top(t) < ctx.Root.ActualHeight).OrderBy(Top).Select(t => t.Text[4..].Split('.').Select(int.Parse).ToArray()).ToList();
            ctx.Expect(shown.Count > 5, $"list.lazy-sections: {when} there should be rows in view, were {shown.Count}");
            for (var i = 1; i < shown.Count; i++)
            {
                var (a, b) = (shown[i - 1], shown[i]);
                var follows = a[0] == b[0] ? b[1] == a[1] + 1 : b[0] == a[0] + 1 && b[1] == 0 && a[1] == counts[a[0]] - 1;
                if (!follows) ctx.Expect(false, $"list.lazy-sections: {when} rows are missing between {a[0]}.{a[1]} and {b[0]}.{b[1]}");
            }
        }
        async Task ScrollTo(double offset)
        {
            scroller.ChangeView(null, offset, null, true);
            await Task.Delay(400);
        }

        var first = Rows().Count;
        ctx.Expect(first < counts.Sum() * 2 / 3, $"list.lazy-sections: far rows should wait, {first} of {counts.Sum()} were made");
        Console.WriteLine($"short sections: {first} of {counts.Sum()} rows made first");
        ExpectWhole("at first");
        // To the end at once, and back up in steps: sections above the view are then made while others are looked at.
        await ScrollTo(scroller.ScrollableHeight);
        ExpectWhole("at the end");
        while (scroller.VerticalOffset > 1)
        {
            var kept = Rows().Where(t => Top(t) >= 0).MinBy(Top)!;
            var (top, step) = (Top(kept), Math.Min(250, scroller.VerticalOffset));
            await ScrollTo(scroller.VerticalOffset - step);
            // Rows made above it don't move what is in view.
            if (scroller.VerticalOffset > 1) ctx.Expect(Math.Abs(Top(kept) - top - step) < 2, $"list.lazy-sections: '{kept.Text}' should move by {step:F0}, moved by {Top(kept) - top:F0}");
            ExpectWhole($"at {scroller.VerticalOffset:F0}");
        }
        for (var at = 0.0; at < scroller.ScrollableHeight; at += 400) await ScrollTo(at);
        await ScrollTo(scroller.ScrollableHeight);
        ctx.Expect(Rows().Count == counts.Sum(), $"list.lazy-sections: all rows should be there in the end, were {Rows().Count} of {counts.Sum()}");
        await ScrollTo(0);
    }

    /// <summary>TepPaddedFramesDemoView: layout.frame.padding.</summary>
    private static async Task CheckPaddedFramesAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("frames");
        Windows.Foundation.Rect Box(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
        var origin = Box("in stack");
        void At(string id, double left, double top, double width, double height)
        {
            var box = Box(id);
            ctx.Expect(Math.Abs(box.Left - origin.Left - left) <= 1.5 && Math.Abs(box.Top - origin.Top - top) <= 1.5 && Math.Abs(box.Width - width) <= 1.5 && Math.Abs(box.Height - height) <= 1.5,
                $"layout.frame.padding: '{id}' should be {width}x{height} at {left},{top}, not {box.Width:F0}x{box.Height:F0} at {box.Left - origin.Left:F0},{box.Top - origin.Top:F0}");
        }
        // The first frame starts 30 to the left of what is in it.
        At("in stack", 0, 0, 120, 60);
        At("in layers", 140, 10, 80, 40);
        At("color", 250, 10, 80, 40);
        At("in row", -20, 80, 80, 40);
        var (end, end2, wide) = (ctx.BoundsOfText("End") ?? default, ctx.BoundsOfText("End 2") ?? default, ctx.BoundsOfText("Wide enough") ?? default);
        ctx.Expect(Math.Abs(end.Left - origin.Left - 350) <= 1.5, $"layout.frame.padding: the first row's end should be at 350, not {end.Left - origin.Left:F0}");
        ctx.Expect(Math.Abs(end2.Left - origin.Left - 420) <= 1.5, $"layout.frame.padding: the second row's end should be at 420, not {end2.Left - origin.Left:F0}");
        ctx.Expect(Math.Abs(wide.Left + wide.Width / 2 - origin.Left - 180) <= 1.5, $"layout.frame.padding: the text should be in the middle of its frame, not at {wide.Left + wide.Width / 2 - origin.Left:F0}");
        // Padding after the frame is around it: these are 44, 44, 50 and 70 wide with their backgrounds.
        At("padded color", 26, 162, 40, 20);
        At("in padded stack", 83, 165, 40, 20);
        var end3 = ctx.BoundsOfText("End 3") ?? default;
        ctx.Expect(Math.Abs(end3.Left - origin.Left - 218) <= 1.5, $"layout.frame.padding: the third row's end should be at 218, not {end3.Left - origin.Left:F0}");
        var under = ctx.Find<Border>(b => b.Background is not null && b.Child is Border color && Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(color) == "padded color");
        ctx.Expect(under is not null && Math.Abs(ctx.BoundsOf(under).Width - 44) <= 1.5, "layout.frame.padding: the background should show under the padding around a color");
        // decor.background.button: it is around the button, which keeps its bezel and its height.
        // A button without a background tells it.
        var plainHeight = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Add 0") is { } plain ? ctx.BoundsOf(plain).Height : 0;
        foreach (var (name, width) in new[] { ("Go", 0.0), ("Go wide", 180.0), ("Go small", 0.0) })
        {
            var go = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == name);
            var around = go is null ? null : VisualTreeHelper.GetParent(go) as Border;
            var (inner, outer) = (go is null ? default : ctx.BoundsOf(go), around is null ? default : ctx.BoundsOf(around));
            ctx.Expect(around?.Background is not null && !Equals((go!.Background as SolidColorBrush)?.Color, (around.Background as SolidColorBrush)?.Color) &&
                Math.Abs(outer.Width - inner.Width - 20) <= 1.5 && Math.Abs(outer.Height - inner.Height - 20) <= 1.5 && Math.Abs(inner.Height - plainHeight) <= 1.5 &&
                (width == 0 ? inner.Width < 100 : Math.Abs(inner.Width - width) <= 1.5),
                $"decor.background.button: '{name}' should have the background around it (button {inner.Width:F0}x{inner.Height:F0}, background {outer.Width:F0}x{outer.Height:F0}, another button {plainHeight:F0} high)");
        }
        await ctx.InvokeButtonAsync("Add 0");
        var button = ctx.Find<Button>(b => VisualTreeDump.TextOf(b) == "Add 1");
        ctx.Expect(button is not null, "layout.frame.padding: the button should still work");
        if (button is not null)
        {
            var box = ctx.BoundsOf(button);
            ctx.Expect(Math.Abs(box.Left + box.Width / 2 - origin.Left - 350) <= 1.5 && box.Width <= 100, $"layout.frame.padding: the button should be in the middle of its frame ({box.Width:F0} wide around {box.Left + box.Width / 2 - origin.Left:F0})");
        }
    }

    /// <summary>TepMapAndTipsDemoView: what TepMapKit and TepTipKit draw with ordinary views.</summary>
    private static async Task CheckMapAndTipsAsync(HarnessContext ctx)
    {
        await ctx.ExpectSoonAsync("Falls", "maps: the marker should have its title");
        await ctx.ExpectSoonAsync("© Test maps", "maps: the credit of the map's makers should be on it");
        await Task.Delay(1000); // The tiles come after the marker.
        ctx.ExpectText("Hold to sort");
        await ctx.CaptureAsync("first");
        var map = ctx.BoundsOf(ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == "map")!);
        ctx.Expect(Math.Abs(map.Width - 300) <= 1.5 && Math.Abs(map.Height - 300) <= 1.5, $"maps: the map should be 300 wide and high, not {map}");
        var title = ctx.BoundsOfText("Falls")!.Value;
        ctx.Expect(Math.Abs(title.Left + title.Width / 2 - map.Left - 150) <= 3, $"maps: the title should be below the marker in the middle ({title} in {map})");

        using var mouse = ctx.TakeMouse();
        if (mouse is null)
        {
            ctx.Expect(false, "maps: the harness window is not in the foreground, so the mouse was not used");
            return;
        }
        // Past the marker, the buttons and the credit.
        static bool IsCyan(Windows.UI.Color c) => c.R < 60 && c.G > 200 && c.B > 200;
        for (var step = 1; step < 24; step++)
            foreach (var (x, y) in new[] { (0.03, step / 25.0), (step / 25.0, 0.32), (step / 25.0, 0.8) })
            {
                var color = mouse.ColorNow(new(map.Left + 300 * x, map.Top + 300 * y));
                ctx.Expect(IsCyan(color), $"maps: no gap should be between the tiles, but {color} is at {x:F2}, {y:F2}");
            }

        async Task ClickAsync(Windows.Foundation.Point at)
        {
            await mouse.MoveAsync(at);
            await mouse.LeftAsync(down: true);
            await mouse.LeftAsync(down: false);
        }
        await ClickAsync(new(map.Left + 150, title.Top - 22));
        await ctx.ExpectSoonAsync("marker falls, still, far", "maps: a click should choose the marker");
        var start = new Windows.Foundation.Point(map.Left + 220, map.Top + 220);
        await mouse.MoveAsync(start);
        await mouse.LeftAsync(down: true);
        for (var i = 1; i <= 8; i++) await mouse.MoveAsync(new(start.X - 15 * i, start.Y));
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("marker falls, moved, far", "maps: dragging should move the map");
        ctx.Expect(ctx.Find<ButtonBase>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Zoom in") is not null, "maps: the button should have its name");
        if (ctx.Find<ButtonBase>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Zoom in") is { } nearer)
        {
            var box = ctx.BoundsOf(nearer);
            ctx.Expect(!IsCyan(mouse.ColorNow(new(box.Left + 6, box.Top + box.Height / 2))), "maps: the map shouldn't show through its buttons");
            await ClickAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
        }
        await ctx.ExpectSoonAsync("marker falls, moved, near", "maps: the button should show less of the world");
        await ctx.CaptureAsync("used");

        await ctx.InvokeButtonAsync("Show the other");
        await ctx.InvokePopupButtonAsync("Learn");
        await ctx.ExpectSoonAsync("tip open, action learn", "tips: the action in a popover should be told");
        if (ctx.Find<ButtonBase>(b => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(b) == "Close") is { } close)
        {
            var box = ctx.BoundsOf(close);
            await ClickAsync(new(box.Left + box.Width / 2, box.Top + box.Height / 2));
        }
        await ctx.ExpectSoonAsync("tip closed, action learn", "tips: the button should close the tip");
        ctx.Expect(ctx.BoundsOfText("Hold to sort") is null, "tips: a closed tip should be gone");
        await ctx.CaptureAsync("closed");
    }

    /// <summary>TepStackFramesDemoView: layout.frame.stack.</summary>
    private static async Task CheckStackFramesAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("stackframes");
        Windows.Foundation.Rect Box(string id) =>
            ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
        var origin = Box("start");
        void At(string id, double left, double top, double width, double height)
        {
            var box = Box(id);
            ctx.Expect(Math.Abs(box.Left - origin.Left - left) <= 1.5 && Math.Abs(box.Top - origin.Top - top) <= 1.5 && Math.Abs(box.Width - width) <= 1.5 && Math.Abs(box.Height - height) <= 1.5,
                $"layout.frame.stack: '{id}' should be {width}x{height} at {left},{top}, not {box.Width:F0}x{box.Height:F0} at {box.Left - origin.Left:F0},{box.Top - origin.Top:F0}");
        }
        // The frames start at 20, 230 and 440.
        At("centered short", 80, 0, 40, 20);
        At("centered long", 80, 20, 80, 20);
        At("trailing short", 350, 0, 40, 20);
        At("trailing long", 350, 20, 80, 20);
        At("corner short", 440, 0, 40, 20);
        At("corner long", 440, 20, 80, 20);
        // The first row is 60 high, so the second starts at 70.
        At("row short", 0, 100, 20, 20);
        At("row long", 20, 100, 20, 40);
        At("filled short", 50, 70, 40, 20);
        At("filled long", 50, 90, 200, 20);
        // 390 is left of the 650 for the last one.
        At("widest short", 415, 70, 40, 20);
        At("widest long", 415, 90, 80, 20);
        // The third row starts at 180, its frames at 0, 210 and 420; the last row at 250.
        At("least view", 0, 180, 40, 20);
        At("least ground", 0, 180, 40, 20);
        At("under view", 370, 220, 40, 20);
        At("under mark", 370, 220, 10, 10);
        At("layers long", 540, 180, 80, 20);
        At("layers short", 540, 180, 40, 20);
        At("most view", 610, 250, 40, 20);
        At("most ground", 610, 250, 40, 20);
        // A layer that fills makes the block as large as the frame, also one with a .position; an .offset changes no size.
        At("filling ground", 0, 280, 200, 40);
        At("filling mark", 0, 280, 40, 20);
        At("moved long", 330, 280, 80, 20);
        At("moved short", 340, 280, 40, 20);
        At("placed view", 450, 280, 40, 20);
        At("placed mark", 420, 280, 20, 20);
        // Right to left, the trailing end is the left one.
        At("mirrored long", 0, 330, 80, 20);
        At("mirrored short", 40, 330, 40, 20);
        At("turned long", 270, 330, 80, 20);
        At("turned short", 270, 330, 40, 20);
        foreach (var left in new[] { 290, 270 })
        {
            await ctx.InvokeButtonAsync("Turn");
            await Task.Delay(200);
            At("turned long", left, 330, 80, 20);
            At("turned short", left, 330, 40, 20);
        }
    }

    /// <summary>TepSpokenActionsDemoView: a11y.actions.</summary>
    private static async Task CheckSpokenActionsAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("spokenactions");
        FrameworkElement? Named(string name) => ctx.TepElements().Concat(VisualTreeDump.Walk(ctx.Root)).OfType<FrameworkElement>()
            .FirstOrDefault(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(e) == name);
        async Task Press(FrameworkElement? element, string name, string expected)
        {
            var peer = element is null ? null : FrameworkElementAutomationPeer.CreatePeerForElement(element);
            if (peer?.GetPattern(PatternInterface.Invoke) is not IInvokeProvider press)
            {
                ctx.Expect(false, $"a11y.actions: '{name}' should be there to press ({peer?.GetClassName() ?? "no element"})");
                return;
            }
            press.Invoke();
            await Task.Delay(200);
            ctx.ExpectText($"Last: {expected}");
        }
        async Task Choose(FrameworkElement? element, string name, string item, string expected)
        {
            if (element is null) { ctx.Expect(false, $"a11y.actions: there is no '{name}'"); return; }
            FrameworkElementAutomationPeer.CreatePeerForElement(element).ShowContextMenu();
            await Task.Delay(400);
            var items = VisualTreeHelper.GetOpenPopupsForXamlRoot(ctx.Root.XamlRoot).Where(p => p.Child is not null)
                .SelectMany(p => VisualTreeDump.Walk(p.Child)).OfType<MenuFlyoutItem>().ToList();
            var wanted = items.FirstOrDefault(i => i.Text == item);
            ctx.Expect(wanted is not null, $"a11y.actions: the menu of '{name}' should have '{item}' (it has: {string.Join(", ", items.Select(i => i.Text))})");
            if (wanted is null) return;
            (FrameworkElementAutomationPeer.CreatePeerForElement(wanted).GetPattern(PatternInterface.Invoke) as IInvokeProvider)?.Invoke();
            await Task.Delay(300);
            ctx.ExpectText($"Last: {expected}");
        }

        // Cells that can be pressed are laid out like those that cannot.
        for (var column = 1; column < 4; column++)
        {
            if (Named($"Cell 1.{column}") is not { } plain || Named($"Cell 2.{column}") is not { } pressable) { ctx.Expect(false, $"a11y.actions: cell {column} is missing"); continue; }
            var (a, b) = (ctx.BoundsOf(plain), ctx.BoundsOf(pressable));
            ctx.Expect(Math.Abs(a.Left - b.Left) <= 1 && Math.Abs(a.Width - b.Width) <= 1 && Math.Abs(a.Height - b.Height) <= 1,
                $"a11y.actions: cell {column} should have the same place and size with an action ({b}, not {a})");
            var peer = FrameworkElementAutomationPeer.CreatePeerForElement(pressable);
            ctx.Expect(peer.GetAutomationId() == $"cell2.{column}" && peer.GetHelpText() == "Marks it", $"a11y.actions: cell {column} should keep its identifier and hint");
            ctx.Expect(peer.GetChildren() is null or { Count: 0 }, $"a11y.actions: cell {column} should be one element");
        }
        await Press(Named("Cell 2.2"), "Cell 2.2", "marked 2");
        await Choose(Named("Cell 2.3"), "Cell 2.3", "Clear", "cleared 3");
        // What stands for a text: the element around it that has its name.
        FrameworkElement? HostOf(string text) => ctx.TextBlockWith(text)?.Parent is FrameworkElement host
            && FrameworkElementAutomationPeer.CreatePeerForElement(host)?.GetName() == text ? host : null;
        await Press(HostOf("A picture"), "A picture", "text");
        await Choose(HostOf("A row"), "A row", "Archive", "archived");
        await Choose(Named("Rating"), "Rating", "Decrease", "less");
        await Choose(Named("Rating"), "Rating", "Increase", "more");
        await Press(ctx.TepElements().OfType<TepWinUI.Host.TepTapGestureHost>().FirstOrDefault(), "Open", "opened");
        var options = ctx.TepElements().OfType<Button>().FirstOrDefault();
        await Press(options, "Options", "pressed");
        await Choose(options, "Options", "Pin", "pinned");
    }

    /// <summary>TepScenePhaseDemoView: scenes.phase.</summary>
    private static async Task CheckScenePhaseAsync(HarnessContext ctx)
    {
        async Task Expect(string when, string now, string had)
        {
            await Task.Delay(700);
            ctx.Expect(ctx.TextBlockWith($"Now {now}") is not null && ctx.TextBlockWith($"Had {had}") is not null,
                $"scenes.phase: {when}, the phase should be {now} after '{had}' (it is: {string.Join(", ", ctx.TepElements().OfType<TextBlock>().Select(t => t.Text))})");
        }
        var presenter = (Microsoft.UI.Windowing.OverlappedPresenter)ctx.Window.AppWindow.Presenter;
        ctx.Expect(ctx.Find<TextBlock>(t => t.Text.StartsWith("Had active")) is not null, "scenes.phase: the views should see a window that opens become active");
        // Restoring a window puts it in front, whatever had the keyboard when the check started.
        presenter.Minimize();
        await Task.Delay(700);
        presenter.Restore(true);
        await Task.Delay(700);
        var before = ctx.Find<TextBlock>(t => t.Text.StartsWith("Had "))!.Text[4..];
        ctx.Expect(before.EndsWith("background active", StringComparison.Ordinal), $"scenes.phase: a restored window should be active (it had: {before})");
        var activated = ctx.Find<TextBlock>(t => t.Text.StartsWith("Activated "))!.Text;

        // Another window of the app takes the keyboard: nothing changes.
        var other = new Window { Content = new TextBlock { Text = "Other" } };
        other.Activate();
        await Expect("with another window of the app in front", "active", before);
        other.Close();
        await Expect("back in the window", "active", before);
        // The desktop is another program's.
        SetForegroundWindow(GetShellWindow());
        await Expect("with another program in front", "inactive", before + " inactive");
        presenter.Minimize();
        await Expect("minimized", "background", before + " inactive background");
        presenter.Restore(true);
        await Expect("restored", "active", before + " inactive background active");
        ctx.Expect(ctx.Find<TextBlock>(t => t.Text.StartsWith("Activated "))!.Text != activated, "scenes.phase: the app should be told that it became active");
    }

    [DllImport("user32.dll")]
    private static extern nint GetShellWindow();

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool SetForegroundWindow(nint window);

    /// <summary>TepFixedSizeDemoView: layout.fixed-size.stack.</summary>
    private static async Task CheckFixedSizeAsync(HarnessContext ctx)
    {
        await ctx.CaptureAsync("fixedsize");
        // The same three buttons, first with all the room they want and then in the narrow row.
        var all = ctx.TepElements().OfType<Button>().Where(b => b.ActualWidth > 0).Select(b => ctx.BoundsOf(b)).OrderBy(b => b.Top).ThenBy(b => b.Left).Take(6).ToList();
        ctx.Expect(all.Count == 6, $"layout.fixed-size.stack: there should be 6 buttons, not {all.Count}");
        if (all.Count == 6)
        {
            for (var i = 0; i < 3; i++)
                ctx.Expect(Math.Abs(all[i].Width - all[i + 3].Width) <= 1, $"layout.fixed-size.stack: button {i + 1} should keep its width of {all[i].Width:F0} in the narrow row, not {all[i + 3].Width:F0}");
            ctx.Expect(Math.Abs(all[5].Right - all[0].Left - 280) <= 1.5, $"layout.fixed-size.stack: the last button should end at the row's end, 280, not {all[5].Right - all[0].Left:F0}");
        }

        // controls.title-font: a title of the control's own has the font of the control, or of a view around it.
        string FontOf(string text) => ctx.TextBlockWith(text) is { } t ? $"{t.FontSize} {t.FontWeight.Weight} {t.FontStyle}" : "missing";
        void Same(string title, string text) => ctx.Expect(FontOf(title) == FontOf(text), $"controls.title-font: '{title}' should look like '{text}' ({FontOf(title)}, not {FontOf(text)})");
        Same("Large title", "Large text");
        ctx.Expect(FontOf("Plain title") == "14 400 Normal", $"controls.title-font: a title with no font of its own should be as usual, not {FontOf("Plain title")}");
        foreach (var kind in new[] { "button", "prominent", "menu", "box", "toggle", "switch" }) Same($"Small {kind}", "Small text");
        ctx.Expect(FontOf("Small text") == "12 700 Italic", $"controls.title-font: the text to compare with was {FontOf("Small text")}");
        await ctx.InvokeButtonAsync("Large title");
        await Task.Delay(200);
        Same("Large title", "Plain title");
        await ctx.InvokeButtonAsync("Large title");
        await Task.Delay(200);
        Same("Large title", "Large text");
    }

    /// <summary>TepMovedDemoView: styles.background.moves.</summary>
    private static async Task CheckMovedAsync(HarnessContext ctx)
    {
        // The border that draws a text's background.
        Border? Back(string text) => ctx.TextBlockWith(text) is { } block ? VisualTreeHelper.GetParent(block) as Border : null;
        double Shown(string text)
        {
            var opacity = 1.0;
            for (DependencyObject? at = ctx.TextBlockWith(text); at is UIElement element; at = VisualTreeHelper.GetParent(at)) opacity *= element.Opacity;
            return opacity;
        }
        void Around(string text)
        {
            var inner = ctx.BoundsOfText(text) ?? default;
            var outer = Back(text) is { } back ? ctx.BoundsOf(back) : default;
            ctx.Expect(inner.Width > 0 && outer.Left <= inner.Left + 0.5 && outer.Right >= inner.Right - 0.5 && outer.Top <= inner.Top + 0.5 && outer.Bottom >= inner.Bottom - 0.5,
                $"styles.background.moves: the background of '{text}' should be around it ({outer} around {inner})");
        }

        await Task.Delay(500);
        foreach (var text in new[] { "A first label that is long", "The second label", "Third", "Moved", "Grown", "Faded" }) Around(text);
        var first = ctx.BoundsOfText("A first label that is long") ?? default;
        var second = ctx.BoundsOfText("The second label") ?? default;
        ctx.Expect(second.Top >= first.Bottom && Math.Abs(second.Left - first.Left) <= 1, $"styles.background.moves: the second label should be on a row of its own ({second} below {first})");
        ctx.Expect(Math.Abs((ctx.BoundsOfText("Moved") ?? default).Left - first.Left - 60) <= 1, "styles.background.moves: .offset should move the text once");
        ctx.Expect(Back("Faded") is { } faded && Math.Abs(faded.Opacity - 0.4) < 0.01 && Math.Abs(Shown("Faded") - 0.4) < 0.01, "styles.background.moves: the background should fade with its text");
        await ctx.CaptureAsync("moved");

        // A border, and a move, that come later.
        await ctx.InvokeButtonAsync("Change");
        await Task.Delay(500);
        Around("Later");
        ctx.Expect(Math.Abs((ctx.BoundsOfText("Later") ?? default).Left - first.Left - 80 + 6) <= 1.5 && Math.Abs(Shown("Later") - 0.5) < 0.01,
            $"styles.background.moves: a text that gets a border should move 80 and fade to half, once (at {(ctx.BoundsOfText("Later") ?? default).Left - first.Left:F0}, {Shown("Later"):F2})");
    }

    /// <summary>TepSpacerPriorityDemoView: layout.spacer.priority, sizes as measured on macOS.</summary>
    private static Task CheckSpacerPriorityAsync(HarnessContext ctx)
    {
        void Sized(string id, double width, double height)
        {
            var box = ctx.Find<FrameworkElement>(e => Microsoft.UI.Xaml.Automation.AutomationProperties.GetAutomationId(e) == id) is { } view ? ctx.BoundsOf(view) : default;
            ctx.Expect(Math.Abs(box.Width - width) <= 1.5 && Math.Abs(box.Height - height) <= 1.5,
                $"layout.spacer.priority: '{id}' should be {width}x{height}, not {box.Width:F0}x{box.Height:F0}");
        }
        Windows.Foundation.Rect Field(string placeholder) =>
            ctx.Find<TextBox>(t => t.PlaceholderText == placeholder) is { } field ? ctx.BoundsOf(field) : default;

        Sized("over spacer", 40, 100);
        Sized("over minimum", 40, 80);
        Sized("first of two", 40, 50);
        Sized("second of two", 40, 50);
        Sized("beside spacer", 100, 40);
        var whole = Field("Whole row");
        ctx.Expect(Math.Abs(whole.Width - 200) <= 1.5, $"layout.spacer.priority: a field should fill its row, not {whole.Width:F0} of 200");
        foreach (var (placeholder, end) in new[] { ("Capped", "End"), ("Capped in a stack", "Stack end") })
        {
            var field = Field(placeholder);
            var text = ctx.BoundsOfText(end) ?? default;
            ctx.Expect(Math.Abs(field.Width - 120) <= 1.5 && Math.Abs(field.Left - whole.Left) <= 1.5,
                $"layout.spacer.priority: '{placeholder}' should be 120 wide at the start of its row, not {field.Width:F0} at {field.Left - whole.Left:F0}");
            ctx.Expect(Math.Abs(text.Right - whole.Left - 300) <= 1.5, $"layout.spacer.priority: '{end}' should be at the end of its row, not at {text.Right - whole.Left:F0}");
        }
        return Task.CompletedTask;
    }

    private static async Task CheckClipboardAsync(HarnessContext ctx)
    {
        var before = await ReadClipboardAsync();
        try
        {
            // clipboard.copy: in the first window, whose session is older than its host's connection.
            await ctx.InvokeButtonAsync("Copy");
            await Task.Delay(200);
            ctx.Expect(await ReadClipboardAsync() == "From the app", "clipboard.copy: other programs should see the app's copy");

            // clipboard.local: a text for this PC only is out of the clipboard's history, and expires.
            await ctx.InvokeButtonAsync("Copy a secret");
            await WaitAsync(async () => await ReadClipboardAsync() == "Secret", 4000);
            var secret = Clipboard.GetContent();
            var text = await ReadClipboardAsync();
            ctx.Expect(text == "Secret", $"clipboard.local: it can be pasted, not '{text}'");
            foreach (var mark in new[] { "CanIncludeInClipboardHistory", "CanUploadToCloudClipboard" })
                ctx.Expect(secret.AvailableFormats.Contains(mark), $"clipboard.local: it has no {mark}: {string.Join(", ", secret.AvailableFormats)}");
            await WaitAsync(async () => await ReadClipboardAsync() is null or "", 12000);
            ctx.Expect(await ReadClipboardAsync() is null or "", "clipboard.local: it should be gone after its six seconds");

            // clipboard.paste: what another program copied, not the app's own older copy.
            using (var other = Process.Start(new ProcessStartInfo("clip.exe") { RedirectStandardInput = true, UseShellExecute = false })!)
            {
                await other.StandardInput.WriteAsync("From elsewhere");
                other.StandardInput.Close();
                await other.WaitForExitAsync();
            }
            await ctx.InvokeButtonAsync("Paste from environment");
            await ctx.ExpectSoonAsync("Environment: From elsewhere", "clipboard.paste: the environment's clipboard should paste it");
            await ctx.InvokeButtonAsync("Paste from pasteboard");
            await ctx.ExpectSoonAsync("Pasteboard: From elsewhere", "clipboard.paste: the pasteboard should paste it");
        }
        finally
        {
            // The machine's owner may be using it.
            var package = new DataPackage();
            package.SetText(before ?? "");
            Clipboard.SetContent(package);
            Clipboard.Flush();
        }

        // A slow computer takes its time for both the copy and its end.
        static async Task WaitAsync(Func<Task<bool>> isDone, int most)
        {
            for (var waited = 0; waited < most && !await isDone(); waited += 200) await Task.Delay(200);
        }

        static async Task<string?> ReadClipboardAsync()
        {
            var content = Clipboard.GetContent();
            return content.Contains(StandardDataFormats.Text) ? await content.GetTextAsync() : null;
        }
    }

    private static Task CheckFileFoldersAsync(HarnessContext ctx)
    {
        // files.directory: none of these dialogs is shown.
        var folder = Directory.CreateTempSubdirectory("tepui-start-").FullName;
        try
        {
            var start = TepFileDialogs.StartOf(new TepWinUIFileRequest(1, "open", Directory: folder.Replace('\\', '/')));
            ctx.Expect(string.Equals(start, folder, StringComparison.OrdinalIgnoreCase), $"files.directory: it should start in {folder}, not {start ?? "none"}");
            start = TepFileDialogs.StartOf(new TepWinUIFileRequest(2, "open", Directory: Path.Combine(folder, "missing")));
            ctx.Expect(start is null || !start.StartsWith(folder, StringComparison.OrdinalIgnoreCase), $"files.directory: a folder that isn't there should be left out ({start})");
        }
        finally
        {
            Directory.Delete(folder);
        }
        return Task.CompletedTask;
    }

    private static async Task CheckFilesAsync(HarnessContext ctx)
    {
        var folder = Directory.CreateTempSubdirectory("tepui-files-").FullName;
        string one = Path.Combine(folder, "One.txt"), two = Path.Combine(folder, "Two.txt"), saved = Path.Combine(folder, "Saved");
        File.WriteAllText(one, "first text");
        File.WriteAllText(two, "second text");
        try
        {
            // files.open: with the app's own words, over its window.
            var dialog = await OpenAsync("Open one");
            ctx.Expect(dialog.Title == "Pick a note", $"files.open: the message should be the title, not '{dialog.Title}'");
            ctx.Expect(dialog.AcceptLabel.Replace("&", "") == "Use it", $"files.open: the button should say 'Use it', not '{dialog.AcceptLabel}'");
            await dialog.AcceptAsync(one);
            await ctx.ExpectSoonAsync("Read first text", "files.open: the app should read the chosen file");

            // files.cancel: closing the dialog changes nothing, and it opens again.
            dialog = await OpenAsync("Open one");
            await dialog.CancelAsync();
            await Task.Delay(300);
            ctx.Expect(ctx.HasText("Read first text"), "files.cancel: nothing should change");

            dialog = await OpenAsync("Open many");
            await dialog.AcceptAsync($"\"{one}\" \"{two}\"");
            await ctx.ExpectSoonAsync("Chose One.txt and Two.txt", "files.many: both files should arrive");

            // files.save: a name Windows accepts, and the type's extension.
            dialog = await OpenAsync("Save");
            ctx.Expect(dialog.FileName.StartsWith("A- note", StringComparison.Ordinal), $"files.save: the suggested name should be 'A- note', not '{dialog.FileName}'");
            await dialog.AcceptAsync(saved);
            await ctx.ExpectSoonAsync("Saved Saved.txt", "files.save: the app should learn the name");
            ctx.Expect(File.Exists(saved + ".txt") && File.ReadAllText(saved + ".txt") == "Saved text", "files.save: the file should hold the text");

            // files.move: into the folder that is chosen, and nowhere if none is.
            var target = Directory.CreateDirectory(Path.Combine(folder, "Target")).FullName;
            dialog = await OpenAsync("Move");
            await dialog.CancelAsync();
            await ctx.ExpectSoonAsync("Not moved", "files.move: the app should hear that no folder was chosen");
            ctx.Expect(File.Exists(one), "files.move: the file should stay without a folder");
            dialog = await OpenAsync("Move");
            await dialog.AcceptAsync(target);
            await ctx.ExpectSoonAsync("Moved One.txt to Target", "files.move: the app should learn the new place");
            ctx.Expect(!File.Exists(one) && File.Exists(Path.Combine(target, "One.txt")) && File.ReadAllText(Path.Combine(target, "One.txt")) == "first text",
                "files.move: the file should be in the folder, and not where it was");
        }
        finally
        {
            Directory.Delete(folder, recursive: true);
        }

        async Task<SystemFileDialog> OpenAsync(string button)
        {
            await ctx.InvokeButtonAsync(button);
            return await SystemFileDialog.WaitAsync(WinRT.Interop.WindowNative.GetWindowHandle(ctx.Window));
        }
    }

    private static async Task CheckLazyStacksAsync(HarnessContext ctx)
    {
        await Task.Delay(600);
        using var taken = ctx.TakeMouse();
        if (taken is not { } mouse)
        {
            ctx.Expect(false, "the window has to be in front for the mouse");
            return;
        }
        ScrollViewer? Scroller(string name) => Identified(ctx, name) is { } view ? VisualTreeDump.Walk(view).OfType<ScrollViewer>().FirstOrDefault() ?? FindAncestor<ScrollViewer>(view, _ => true) : null;
        Windows.Foundation.Rect In(ScrollViewer port, string name)
        {
            if (Identified(ctx, name) is not { } view) return new Windows.Foundation.Rect(-9999, -9999, 0, 0);
            var (at, frame) = (ctx.BoundsOf(view), ctx.BoundsOf(port));
            return new Windows.Foundation.Rect(at.X - frame.X, at.Y - frame.Y, at.Width, at.Height);
        }
        async Task To(ScrollViewer port, double offset, bool across = false)
        {
            port.ChangeView(across ? offset : null, across ? null : offset, null, disableAnimation: true);
            await Task.Delay(350);
        }
        void Near(double value, double wanted, string what) => ctx.Expect(Math.Abs(value - wanted) < 1, $"lists.pinned: {what} should be at {wanted}, not {value:0.#}");

        if (Scroller("down") is not { } down || Scroller("grid") is not { } grid || Scroller("across") is not { } across || Scroller("columns") is not { } columns)
        {
            ctx.Expect(false, "lists.pinned: the four scroll views should be there");
            return;
        }

        await To(down, 200);
        Near(In(down, "header 0").Y, 0, "the header of the section in view");
        await To(down, 420);
        Near(In(down, "header 0").Y, -20, "a header at the end of its rows");
        Near(In(down, "header 1").Y, 40, "the next header");
        await To(down, 600);
        Near(In(down, "header 1").Y, 0, "the next header, once it is the one in view,");
        Near(In(down, "footer 0").Y, 440 - 600, "a footer that isn't pinned");
        // Clicks go where it shows.
        var at = ctx.BoundsOf(Identified(ctx, "header 1")!);
        await mouse.MoveAsync(new Windows.Foundation.Point(at.X + at.Width / 2, at.Y + 20));
        await mouse.LeftAsync(down: true);
        await mouse.LeftAsync(down: false);
        await ctx.ExpectSoonAsync("Header 1: 1", "lists.pinned: a click on a button in a pinned header should count");
        // The compositor scrolls while the app is busy: the header must not wait for it.
        var corner = ctx.BoundsOf(down);
        await To(down, 480);
        down.ChangeView(null, 800, null);
        await Task.Delay(30);
        var red = 0;
        for (var i = 0; i < 40; i++)
        {
            Thread.Sleep(10);
            if (mouse.ColorNow(new Windows.Foundation.Point(corner.X + 6, corner.Y + 4)) is { R: > 240, G: < 20, B: < 20 }) red++;
        }
        ctx.Expect(red == 40, $"lists.pinned: a header should stay in view while the app is busy, not {red} of 40 times");
        await Task.Delay(500);

        Near(In(across, "start").X, 0, "a header at the start of a row");
        Near(In(across, "end").X, 472, "a footer at the end of what shows");
        await To(across, 300, across: true);
        Near(In(across, "start").X, 0, "a header in a row that is scrolled");
        Near(In(across, "end").X, 472, "a footer in a row that is scrolled");

        Near(In(grid, "grid header 0").Width, 240, "the end of a section's header in a grid");
        Near(In(grid, "cell 0.0") is var one ? one.Y + one.Height / 2 : 0, 50, "the middle of the first line of a section in a grid");
        Near(In(grid, "cell 0.3") is var four ? four.Y + four.Height / 2 : 0, 100, "the middle of the second line of a section in a grid");
        Near(In(grid, "cell 0.3").X, In(grid, "cell 0.0").X, "the fourth of three columns");
        Near(In(grid, "grid footer 0").Y, 180, "a pinned footer in a grid");
        Near(In(grid, "grid header 1").Y, 260, "the next section in a grid, after a line that isn't full,");

        List<int> Built() => ctx.All().OfType<TextBlock>().Where(t => t.Text.StartsWith("Column ", StringComparison.Ordinal)).Select(t => int.Parse(t.Text[7..])).Order().ToList();
        var first = Built();
        ctx.Expect(first.Count is >= 8 and <= 80, $"lists.columns: a LazyHStack should build the first of 1000 views, not {first.Count}");
        ctx.Expect(Math.Abs(columns.ExtentWidth - 99990) < 20, $"lists.columns: there should be room for all of them, not {columns.ExtentWidth:0}");
        await To(columns, 20000, across: true);
        var then = Built();
        ctx.Expect(then.Count is >= 206 and <= 300 && then[^1] == then.Count - 1, $"lists.columns: those before what shows should be built, not {then.Count}");
        var place = ctx.TextBlockWith("Column 201") is { } column ? ctx.BoundsOf(column) : default;
        Near(place.X + place.Width / 2 - ctx.BoundsOf(columns).X, 145, "the middle of view 201 of a long row");
        ctx.Expect(Math.Abs(columns.HorizontalOffset - 20000) < 1 && Math.Abs(columns.ExtentWidth - 99990) < 20, "lists.columns: building more should not move what shows");
    }

    private static async Task CheckLongListsAsync(HarnessContext ctx)
    {
        // lists.header-view: a header given as text is like one given as a title.
        if (ctx.TextBlockWith("Header view") is { } headerView && ctx.TextBlockWith("Short section") is { } headerTitle)
        {
            ctx.Expect(Math.Abs(ctx.BoundsOf(headerView).Left - ctx.BoundsOf(headerTitle).Left) < 1,
                $"lists.header-view: should start where a title does ({ctx.BoundsOf(headerView).Left:F0} vs {ctx.BoundsOf(headerTitle).Left:F0})");
            ctx.Expect(headerView.FontWeight.Weight == headerTitle.FontWeight.Weight, "lists.header-view: should have a title's weight");
        }
        else ctx.Expect(false, "lists.header-view: both headers should show");

        ScrollViewer? ScrollerOf(string row) =>
            ctx.TextBlockWith(row) is { } text ? FindAncestor<ScrollViewer>(text, _ => true) : null;
        List<(int Row, double Top)> Visible(string prefix, ScrollViewer scroller)
        {
            var frame = ctx.BoundsOf(scroller);
            return ctx.All().OfType<TextBlock>()
                .Where(t => t.Text.StartsWith(prefix, StringComparison.Ordinal))
                .Select(t => (Row: int.Parse(t.Text[prefix.Length..]), Bounds: ctx.BoundsOf(t)))
                .Where(t => t.Bounds.Bottom > frame.Top && t.Bounds.Top < frame.Bottom)
                .Select(t => (t.Row, t.Bounds.Top))
                .OrderBy(t => t.Top)
                .ToList();
        }
        int RowsIn(string prefix, ScrollViewer scroller) => ScrollerOf(Visible(prefix, scroller).Select(r => prefix + r.Row).FirstOrDefault() ?? "") == scroller
            ? Visible(prefix, scroller).Count : 0;
        int Built(string prefix) => ctx.All().OfType<TextBlock>().Count(t => t.Text.StartsWith(prefix, StringComparison.Ordinal));
        async Task ScrollAsync(ScrollViewer scroller, double y)
        {
            scroller.ChangeView(null, y, null, disableAnimation: true);
            await Task.Delay(350);
            // Rows built for a jump can take longer on a busy machine.
            for (var i = 0; i < 30 && Math.Max(RowsIn("List row ", scroller), RowsIn("Stack row ", scroller)) <= 4; i++) await Task.Delay(100);
            // The rows of the place it left go a moment after the new ones come.
            for (var i = 0; i < 30 && Math.Max(Built("List row "), Built("Stack row ")) >= 200; i++) await Task.Delay(100);
        }
        // No gaps: consecutive rows from the top of the viewport to its bottom.
        void ExpectFilled(string prefix, ScrollViewer scroller, string where)
        {
            var rows = Visible(prefix, scroller);
            ctx.Expect(rows.Count > 4 && rows[^1].Row - rows[0].Row == rows.Count - 1 && rows[0].Top - ctx.BoundsOf(scroller).Top < 90 &&
                ctx.BoundsOf(scroller).Bottom - rows[^1].Top < 90,
                $"longlists.filled: {prefix.Trim()}s {where} should fill the viewport, got {string.Join(",", rows.Select(r => r.Row))}");
            ctx.Expect(Built(prefix) < 200, $"longlists.lazy: {where}, {Built(prefix)} {prefix.Trim()}s are built");
        }

        async Task ExpectSteadyAsync(string prefix, ScrollViewer scroller, int step)
        {
            var worst = 0.0;
            for (var i = 0; i < 14; i++)
            {
                if (scroller.VerticalOffset + step < 0) break;
                var before = Visible(prefix, scroller).ToDictionary(r => r.Row, r => r.Top);
                scroller.ChangeView(null, scroller.VerticalOffset + step, null, disableAnimation: true);
                await Task.Delay(130);
                foreach (var (row, top) in Visible(prefix, scroller))
                    if (before.TryGetValue(row, out var was)) worst = Math.Max(worst, Math.Abs(was - top - step));
            }
            ctx.Expect(worst < 3, $"longlists.steady: {prefix.Trim()}s jumped by {worst:0} while scrolling by {step}");
            ExpectFilled(prefix, scroller, $"after steps of {step}");
        }

        await Task.Delay(300);
        var shortList = ScrollerOf("Short row 0");
        ctx.Expect(shortList is { ScrollableHeight: > 100 }, "longlists.scrolls: a List taller than its space should scroll");
        // Rows, tappable or not, and section titles start at the same inset; a row reaches as far as the other edge's.
        double LeftOf(string text) => (ctx.BoundsOfText(text)?.Left ?? double.NaN) - ctx.BoundsOf(shortList!).Left;
        foreach (var text in new[] { "Short section", "Button row", "Plain row", "Short row 0" })
            ctx.Expect(Math.Abs(LeftOf(text) - 16) <= 1, $"longlists.insets: '{text}' should start 16 in, got {LeftOf(text):0.0}");
        ctx.Expect(Math.Abs(LeftOf("Inset row") - 40) <= 1, $"longlists.insets: .listRowInsets(leading: 40) gave {LeftOf("Inset row"):0.0}");
        // longlists.switch-row: a switch row is about as high as a tappable one, not a switch in a row's own room.
        if (ctx.Find<ToggleSwitch>(_ => true) is { } listSwitch && VisualTreeHelper.GetParent(listSwitch) is FrameworkElement switchRow)
        {
            var taken = switchRow.ActualHeight + switchRow.Margin.Top + switchRow.Margin.Bottom;
            ctx.Expect(taken <= 42, $"longlists.switch-row: a switch row should take 40, took {taken:0}");
            ctx.Expect(Math.Abs(LeftOf("Switch in a list") - 16) <= 1, $"longlists.switch-row: its label should start 16 in, got {LeftOf("Switch in a list"):0.0}");
        }
        else ctx.Expect(false, "longlists.switch-row: no switch in the list");
        ctx.Expect(ctx.BoundsOfText("End") is { } end && Math.Abs(ctx.BoundsOf(shortList!).Right - end.Right - 16) <= 1,
            "longlists.insets: a row's trailing content should end 16 from the edge");

        foreach (var prefix in new[] { "List row ", "Stack row " })
        {
            if (ScrollerOf(prefix + "0") is not { } scroller)
            {
                ctx.Expect(false, $"longlists: no scroller around {prefix}0");
                continue;
            }
            ExpectFilled(prefix, scroller, "at the top");
            var extent = scroller.ExtentHeight;
            await ScrollAsync(scroller, scroller.ScrollableHeight / 2);
            ExpectFilled(prefix, scroller, "after a jump to the middle");
            var middle = Visible(prefix, scroller).FirstOrDefault().Row;
            ctx.Expect(middle is > 450 and < 550, $"longlists.jump: halfway should be near row 500, got {middle}");

            // Small steps either way move every row by the step: nothing jumps as rows are replaced,
            // whether they were built before (down, then back) or not (on up from the middle).
            foreach (var step in new[] { 120, -120, -121 }) await ExpectSteadyAsync(prefix, scroller, step);
            await ScrollAsync(scroller, scroller.ScrollableHeight);
            await ScrollAsync(scroller, scroller.ScrollableHeight);
            ExpectFilled(prefix, scroller, "at the end");
            ctx.Expect(Visible(prefix, scroller).LastOrDefault().Row == 999, $"longlists.end: the last {prefix.Trim()} should be 999");
            ctx.Expect(Math.Abs(scroller.ExtentHeight - extent) < extent * 0.05, $"longlists.extent: {extent:0} became {scroller.ExtentHeight:0}");
            await ScrollAsync(scroller, 0);
            ExpectFilled(prefix, scroller, "back at the top");
            ctx.Expect(Visible(prefix, scroller).FirstOrDefault().Row == 0, $"longlists.top: the first {prefix.Trim()} should be 0");
        }

        // A focused row that scrolls out of view does not pull the list back to it.
        if (ScrollerOf("List row 0") is { } list)
        {
            if (FindAncestor<Button>(ctx.TextBlockWith("List row 2")!, _ => true) is { } row) row.Focus(FocusState.Pointer);
            // Not from where the list is: a slow machine may not have done the last step yet.
            for (var offset = 300; offset <= 3600; offset += 300)
            {
                list.ChangeView(null, offset, null, disableAnimation: true);
                await Task.Delay(100);
            }
            ctx.Expect(Math.Abs(list.VerticalOffset - 3600) < 200, $"longlists.focus: the list should stay at 3600, it is at {list.VerticalOffset:0}");
            await ctx.CaptureAsync("scrolled");
            // A row built by scrolling works; a shorter list still fills the viewport.
            var shown = Visible("List row ", list)[3].Row;
            await ctx.InvokeAsync(FindAncestor<Button>(ctx.TextBlockWith($"List row {shown}")!, _ => true)!, $"List row {shown}");
            ctx.ExpectText($"Opened: {shown}");
            await ctx.InvokeButtonAsync("Filter");
            await Task.Delay(400);
            ExpectFilled("List row ", list, "after the list became shorter");
            // Up to the top through rows not built since: the list scrolls by what they differ from the estimate.
            await ScrollAsync(list, list.ScrollableHeight);
            await ExpectSteadyAsync("List row ", list, -170);
            await ScrollAsync(list, 0);
            ctx.Expect(Visible("List row ", list).FirstOrDefault().Row == 0, "longlists.top: the first row should show at the top");
        }
    }

    /// <summary>TepScenesAndMediaDemoView: Settings, DocumentGroup, Window, MenuBarExtra, SidebarCommands, ScenePhase, MultiDatePicker, PasteButton, RenameButton, AsyncImage, PhaseAnimator/KeyframeAnimator, visualEffect/scrollTransition, ImageRenderer, Material, AssetCatalog, NativeRepresentable.</summary>
    private static async Task CheckScenesAsync(HarnessContext ctx)
    {
        ctx.ExpectText("Scenes & Media Conformance");
        ctx.Expect(ctx.Find<TextBlock>(tb => tb.Text.Contains("conformance-aux", StringComparison.Ordinal)) is not null,
            "scenes.descriptors: expected Window/Settings/DocumentGroup/MenuBarExtra summary");
        ctx.ExpectText("Async Placeholder");
        ctx.ExpectText("Phase Ready");
        ctx.ExpectText("Keyframe 100%");
        ctx.ExpectText("Visual Effect");
        ctx.ExpectText("Scroll Transition");
        ctx.ExpectText("Material Card");
        ctx.ExpectText("WinUI Native Host");

        await ctx.InvokeButtonAsync("Rename");
        ctx.ExpectText("Renamed: 1 | Pasted: none");
        ctx.ExpectText("28"); // a day of the MultiDatePicker
    }
}
