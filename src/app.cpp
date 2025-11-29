#include <functional>

#include "sciter-x-window.hpp"
#include "resources_bundle.hpp"

#if defined(WINDOWS)
#include <windows.h>
#include <shlwapi.h>
#pragma comment(lib, "Shlwapi.lib")
#endif

class main_window final : public sciter::window {
public:
  main_window() : window(SW_MAIN | SW_ENABLE_DEBUG) {}
};

int uimain(std::function<int()> run) {
  auto blob = resources_bundle::blob();

#if defined(WINDOWS)
  if (!blob.length) {
    MessageBoxW(nullptr, L"El paquete de recursos está vacío.", L"mi-app", MB_ICONERROR | MB_OK);
    return -1;
  }
#endif

  if (!sciter::archive::instance().open(blob)) {
#if defined(WINDOWS)
    MessageBoxW(nullptr, L"No se pudieron registrar los recursos embebidos.", L"mi-app", MB_ICONERROR | MB_OK);
#endif
    return -2;
  }

#if defined(WINDOWS)
  SciterSetOption(NULL, SCITER_SET_GFX_LAYER, GFX_LAYER_GDI);
#endif

  sciter::om::hasset<main_window> window = new main_window();
  const wchar_t* embedded_url = WSTR("this://app/main.htm");
  if (!window->load(embedded_url)) {
#if defined(WINDOWS)
    wchar_t fallback[MAX_PATH] = {0};
    if (GetModuleFileNameW(NULL, fallback, MAX_PATH)) {
      PathRemoveFileSpecW(fallback);
      wcscat_s(fallback, L"\\app\\main.htm");
      if (window->load(fallback)) {
        MessageBoxW(nullptr,
          L"No se pudo cargar el HTML embebido.\nSe abrió la versión externa (app\\main.htm).",
          L"mi-app", MB_ICONWARNING | MB_OK);
      } else {
        MessageBoxW(nullptr, L"No se pudo cargar this://app/main.htm ni app\\main.htm", L"mi-app", MB_ICONERROR | MB_OK);
        return -3;
      }
    } else {
      MessageBoxW(nullptr, L"No se pudo cargar this://app/main.htm", L"mi-app", MB_ICONERROR | MB_OK);
      return -3;
    }
#else
    return -3;
#endif
  }
  window->expand();

  return run();
}

