#pragma once
#include "FunSDK/JObject.h"

#define JK_SystemInfoEx "SystemInfoEx" 
class SystemInfoEx : public JObject
{
public:
	JStrObj		McuVersion;

public:
    SystemInfoEx(JObject *pParent = NULL, const char *szName = JK_SystemInfoEx):
    JObject(pParent,szName),
	McuVersion(this, "McuVersion"){
	};

    ~SystemInfoEx(void){};
};
