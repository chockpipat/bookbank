//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <tesseract_ocr/tesseract_ocr_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) tesseract_ocr_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "TesseractOcrPlugin");
  tesseract_ocr_plugin_register_with_registrar(tesseract_ocr_registrar);
}
