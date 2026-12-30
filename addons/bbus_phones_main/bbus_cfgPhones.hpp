// Master include file for all BBUS phone, telecom, PBX, EW & FM/AM categories.
class CfgMagazines {
    class CA_Magazine;
    #define BBUS_PHONES_INCLUDE_MAGAZINES
    #include "bbus_cfgPhones_cell.hpp"
    #include "bbus_cfgPhones_sat.hpp"
    #include "bbus_cfgPhones_modems.hpp"
    #include "bbus_cfgPhones_pbx.hpp"
    #include "bbus_cfgPhones_ew.hpp"
    #include "bbus_cfgPhones_fm.hpp"
    #undef BBUS_PHONES_INCLUDE_MAGAZINES
};

class CfgVehicles {
    class Logic;
    class Module_F : Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Checkbox;
            class ModuleDescription;
        };
    };

    #define BBUS_PHONES_INCLUDE_VEHICLES
    #include "bbus_cfgPhones_cell.hpp"
    #include "bbus_cfgPhones_sat.hpp"
    #include "bbus_cfgPhones_modems.hpp"
    #include "bbus_cfgPhones_pbx.hpp"
    #include "bbus_cfgPhones_ew.hpp"
    #include "bbus_cfgPhones_fm.hpp"
    #include "bbus_cfgModules.hpp"
    #undef BBUS_PHONES_INCLUDE_VEHICLES
};
