#pragma once

#include <hyprland/src/plugins/PluginAPI.hpp>
#include <hyprland/src/desktop/DesktopTypes.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/workspace/HLWorkspace.hpp>
#include <cstdint>
#include <functional>

using WORKSPACEID = int64_t;
inline constexpr WORKSPACEID WORKSPACE_INVALID = -1;

inline WORKSPACEID workspaceIdOf(const PHLWORKSPACE& ws) {
    if (!ws)
        return WORKSPACE_INVALID;
    if (const auto NUM = ws->numberedID())
        return static_cast<WORKSPACEID>(*NUM);
    const uint64_t h = std::hash<std::string>{}(ws->addressableName());
    return -static_cast<WORKSPACEID>((h & 0x3FFFFFFFFFFFFFFFULL) + 2);
}

inline bool workspaceIsSpecial(const PHLWORKSPACE& ws) {
    return ws && ws->type() == Workspace::eWorkspaceType::SPECIAL;
}

inline bool windowIsPinned(const PHLWINDOW& w) {
    return w && (w->m_state & Desktop::View::WINDOW_STATE_PINNED);
}

inline HANDLE SCROLLOVERVIEW_HANDLE = nullptr;

bool ensureScrollOverviewHooks();
void disableScrollOverviewHooks();
