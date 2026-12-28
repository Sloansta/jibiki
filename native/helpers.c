// The Windows jobs Blood's libraries don't cover yet: choosing a folder, playing a recording
// and colouring the window frame.
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN32
#include <windows.h>
#include <shobjidl.h>
#include <mmsystem.h>
#include <dwmapi.h>
#include <uxtheme.h>
#include <wchar.h>

// Shows the folder dialog over our window. Writes the path as UTF-8 and returns its length,
// 0 if the user cancelled, or -1 if the dialog could not open.
int32_t jibiki_pick_folder(uint8_t *out, size_t cap) {
    IFileOpenDialog *d = NULL;
    IShellItem *item = NULL;
    PWSTR path = NULL;
    int32_t got = -1;
    HRESULT init = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED);
    if (SUCCEEDED(CoCreateInstance(&CLSID_FileOpenDialog, NULL, CLSCTX_INPROC_SERVER, &IID_IFileOpenDialog, (void **)&d))) {
        DWORD o = 0;
        d->lpVtbl->GetOptions(d, &o);
        d->lpVtbl->SetOptions(d, o | FOS_PICKFOLDERS | FOS_FORCEFILESYSTEM);
        d->lpVtbl->SetTitle(d, L"Choose the folder your dictionaries are in");
        got = d->lpVtbl->Show(d, GetActiveWindow()) == S_OK ? -1 : 0;
        if (got == -1 && SUCCEEDED(d->lpVtbl->GetResult(d, &item))) {
            if (SUCCEEDED(item->lpVtbl->GetDisplayName(item, SIGDN_FILESYSPATH, &path))) {
                int n = WideCharToMultiByte(CP_UTF8, 0, path, (int)wcslen(path), (char *)out, (int)cap, NULL, NULL);
                if (n > 0) got = n;
                CoTaskMemFree(path);
            }
            item->lpVtbl->Release(item);
        }
        d->lpVtbl->Release(d);
    }
    if (SUCCEEDED(init)) CoUninitialize();
    return got;
}

// Plays a sound file in the background, stopping the one before it. Returns 1 when it started.
int32_t jibiki_play(const uint8_t *path, size_t len) {
    WCHAR wide[1024], cmd[1200];
    int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)path, (int)len, wide, 1023);
    if (n <= 0) return 0;
    wide[n] = 0;
    if (wcschr(wide, L'"')) return 0;
    mciSendStringW(L"close jibiki", NULL, 0, NULL);
    swprintf(cmd, 1200, L"open \"%ls\" type mpegvideo alias jibiki", wide);
    if (mciSendStringW(cmd, NULL, 0, NULL)) return 0;
    return mciSendStringW(L"play jibiki", NULL, 0, NULL) == 0;
}

static COLORREF swapped(uint32_t rgb) { return RGB(rgb >> 16 & 255, rgb >> 8 & 255, rgb & 255); }

// The app's icon: 字 in foil on the cover, drawn here so it always matches the colours in use.
static HICON draw_icon(COLORREF cover, COLORREF foil) {
    enum { N = 64 };
    BITMAPINFO bi = { { sizeof(BITMAPINFOHEADER), N, -N, 1, 32, BI_RGB } };
    uint32_t *px = NULL;
    HICON icon = NULL;
    HDC dc = CreateCompatibleDC(NULL);
    HBITMAP art = CreateDIBSection(dc, &bi, DIB_RGB_COLORS, (void **)&px, NULL, 0);
    HBITMAP mask = CreateBitmap(N, N, 1, 1, NULL);
    HFONT font = CreateFontW(-56, 0, 0, 0, FW_BOLD, 0, 0, 0, SHIFTJIS_CHARSET, 0, 0, ANTIALIASED_QUALITY, 0, L"Yu Mincho");
    if (dc && art && mask && font) {
        RECT all = { 0, 0, N, N };
        HGDIOBJ was_art = SelectObject(dc, art), was_font = SelectObject(dc, font);
        HBRUSH cloth = CreateSolidBrush(cover);
        FillRect(dc, &all, cloth);
        DeleteObject(cloth);
        SetBkMode(dc, TRANSPARENT);
        SetTextColor(dc, foil);
        DrawTextW(dc, L"\x5b57", 1, &all, DT_CENTER | DT_VCENTER | DT_SINGLELINE | DT_NOCLIP);
        GdiFlush();
        // GDI leaves the opacity at zero, which would make the whole icon invisible.
        for (int i = 0; i < N * N; i++) px[i] |= 0xff000000u;
        SelectObject(dc, was_art);
        SelectObject(dc, was_font);
        ICONINFO info = { TRUE, 0, 0, mask, art };
        icon = CreateIconIndirect(&info);
    }
    if (font) DeleteObject(font);
    if (mask) DeleteObject(mask);
    if (art) DeleteObject(art);
    if (dc) DeleteDC(dc);
    return icon;
}

static HICON app_icon;

static BOOL CALLBACK frame_one(HWND w, LPARAM p) {
    const COLORREF *c = (const COLORREF *)p;
    if (!(GetWindowLongPtrW(w, GWL_STYLE) & WS_CAPTION)) return TRUE;
    // The cover is dark in both looks, so the buttons always need their light version.
    BOOL dark = TRUE;
    WTA_OPTIONS bare = { WTNCA_NODRAWCAPTION, WTNCA_NODRAWCAPTION };
    DwmSetWindowAttribute(w, 20, &dark, sizeof dark);         // DWMWA_USE_IMMERSIVE_DARK_MODE
    DwmSetWindowAttribute(w, 34, &c[1], sizeof c[1]);         // DWMWA_BORDER_COLOR
    DwmSetWindowAttribute(w, 35, &c[0], sizeof c[0]);         // DWMWA_CAPTION_COLOR
    DwmSetWindowAttribute(w, 36, &c[1], sizeof c[1]);         // DWMWA_TEXT_COLOR
    SetWindowThemeAttribute(w, WTA_NONCLIENT, &bare, sizeof bare);
    if (app_icon) {
        SendMessageW(w, WM_SETICON, ICON_SMALL, (LPARAM)app_icon);
        SendMessageW(w, WM_SETICON, ICON_BIG, (LPARAM)app_icon);
    }
    return TRUE;
}

// Colours the title bar and edge of our window. Windows 10 ignores the colours and keeps its own frame.
int32_t jibiki_frame(uint32_t cover, uint32_t foil) {
    COLORREF c[2] = { swapped(cover), swapped(foil) };
    HICON old = app_icon;
    app_icon = draw_icon(c[0], c[1]);
    EnumThreadWindows(GetCurrentThreadId(), frame_one, (LPARAM)c);
    if (old) DestroyIcon(old);
    return 1;
}
#else
int32_t jibiki_frame(uint32_t cover, uint32_t foil) { (void)cover; (void)foil; return 0; }
int32_t jibiki_pick_folder(uint8_t *out, size_t cap) { (void)out; (void)cap; return -1; }
int32_t jibiki_play(const uint8_t *path, size_t len) { (void)path; (void)len; return 0; }
#endif
