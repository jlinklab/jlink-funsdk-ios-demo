//
//  DeviceRetrievePasswordManager.m
//
//
//  Created by Tony Stark on 2021/10/8.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "DeviceRetrievePasswordManager.h"
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "SVProgressHUD.h"

@interface DeviceRetrievePasswordManager ()

@property (nonatomic,strong) NSMutableDictionary *dicRequestSeq;

@end
@implementation DeviceRetrievePasswordManager

//MARK:获取找回密码能力
- (void)requestRetrievePasswordAbility:(NSString *)devID completed:(RetrievePasswordManagerGetAbilityCallBack)callBack{
    self.getAbilityCallBack = callBack;
    int seq = [self addRequestSeq:devID];
    
    Fun_DevConfigJson_NotLoginPtl(self.msgHandle, devID.UTF8String, "GetSafetyAbility", NULL, 1650, -1, 0, 15000,seq);
}

//MARK:获取安全问题
- (void)requestQuestion:(NSString *)devID completed:(RetrievePasswordManagerGetQuestionCallBack)callBack{
    self.devID = devID;
    self.getQuestionCallBack = callBack;
    
    Fun_DevConfigJson_NotLoginPtl(self.msgHandle, devID.UTF8String, "GetSafetyQuestion", NULL, 1650, -1, 0, 15000,0,0);
}

//MARK:验证安全问题
- (void)checkQuestionAnswers:(NSArray *)arrayAnswers devID:(NSString *)devID completed:(RetrievePasswordManagerCheckQuestionAnswerCallBack)callBack{
    self.devID = devID;
    self.checkAnswerCallBack = callBack;
    
    char cfg[1024];
    const char *szCommand = "CheckSafetyAnswer";
    sprintf(cfg, "{ \"Name\" : \"CheckSafetyAnswer\", \"SessionID\" : \"0x00000002\", \"CheckSafetyAnswer\" : {\"Answer\" : [\"%s\",\"%s\"]} }",[[arrayAnswers objectAtIndex:0] UTF8String],[[arrayAnswers objectAtIndex:1] UTF8String]);
    Fun_DevConfigJson_NotLoginPtl(self.msgHandle, devID.UTF8String, szCommand, (char *)cfg, 1660, -1, 0, 15000,0,0);
}

//MARK:获取验证码
- (void)requestVerificationCode:(NSString *)devID completed:(RetrievePasswordManagerGetVerificationCodeCallBack)callBack{
    self.devID = devID;
    self.getVerificationCodeCallBack = callBack;
    
    Fun_DevConfigJson_NotLoginPtl(self.msgHandle, [self.devID  UTF8String], "GetVerifyQRCode", NULL, 1650, -1, 0, 15000,0,0);
}

//MARK: 扫码方式获取验证码
- (void)requestScanVerificationCode:scanCode completed:(RetrievePasswordManagerGetVerificationCodeCallBack)callBack{
    self.getVerificationCodeCallBack = callBack;
    
    [self dealWithScanerCode:scanCode autoTip:NO];
}

- (void)dealWithScanerCode:(NSString *)qrCode autoTip:(BOOL)autoTip{
    NSString * URLString = [NSString stringWithFormat:@"https://tools.xmeye.net/deviceSuperPassword?text=%@&uuid=%@&appkey=%@",[NSString xmURLEncodedString:qrCode],OCSTR(APPUUID),OCSTR(APPKEY)];
    NSURL *url = [NSURL URLWithString:URLString];
    
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    [NSURLConnection sendAsynchronousRequest:request queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse * _Nullable response, NSData * _Nullable data, NSError * _Nullable connectionError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (data && connectionError == nil) {
                NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:data options:kNilOptions error:nil];
                NSString *code = @"";
                NSString *tip = @"";
                if (![dict.allKeys containsObject:@"sn"]) {
                    //[SVProgressHUD setMinimumDismissTimeInterval:2];
                    [SVProgressHUD showErrorWithStatus:TS("TR_Invalid_QR_code_information")];
                    
                    return;
                }
                if ([dict.allKeys containsObject:@"notifyPhone"]) {
                    tip = [NSString stringWithFormat:@"%@%@",TS("RegCode_Send_To"),[dict objectForKey:@"notifyPhone"]];
                    if (autoTip) {
                        //[SVProgressHUD setMinimumDismissTimeInterval:2];
                        [SVProgressHUD showSuccessWithStatus:tip];
                    }
                }else if ([dict.allKeys containsObject:@"notifyEmail"]){
                    tip = [NSString stringWithFormat:@"%@%@",TS("RegCode_Send_To"),[dict objectForKey:@"notifyEmail"]];
                    if (autoTip) {
                        //[SVProgressHUD setMinimumDismissTimeInterval:2];
                        [SVProgressHUD showSuccessWithStatus:tip];
                    }
                }else if([dict.allKeys containsObject:@"securityCode"]){
                    code = [dict objectForKey:@"securityCode"];
                    if ([code rangeOfString:@"-"].location != NSNotFound) {
                        //[SVProgressHUD setMinimumDismissTimeInterval:2];
                        [SVProgressHUD showErrorWithStatus:TS("TR_Invalid_QR_code_information")];
                        return;
                    }
                    tip = TS("TR_verification_code_populated");
                    [SVProgressHUD dismiss];
                }
                
                if (self.getVerificationCodeCallBack) {
                    self.getVerificationCodeCallBack(1,code,tip);
                }
            }else{
                //[SVProgressHUD setMinimumDismissTimeInterval:2];
                [SVProgressHUD showErrorWithStatus:TS("TR_Invalid_QR_code_information")];
            }
        });
    }];
}

//MARK:验证验证码
- (void)checkCode:(NSString *)code devID:(NSString *)devID completed:(RetrievePasswordManagerCheckVerificationCodeCallBack)callBack{
    self.devID = devID;
    self.checkVerificationCodeCallBack = callBack;
    
    char cfg[1024];
    sprintf(cfg, "{ \"Name\" : \"CheckVerifyCode\", \"SessionID\" : \"0x00000002\", \"CheckVerifyCode\" : {\"VerifyCode\" : \"%s\"} }",[code UTF8String]);
    const char *szCommand = "CheckVerifyCode";
    Fun_DevConfigJson_NotLoginPtl(self.msgHandle, [self.devID UTF8String], szCommand, (char *)cfg, 1650, -1, 0, 15000,0,0);
}

//MARK:重置密码
- (void)resetPassword:(NSString *)password completed:(RetrievePasswordManagerResetPasswordCallBack)callBack{
    self.resetPasswordCallBack = callBack;
    char szUser[128] = {0};
    FUN_DevGetLocalUserName(self.devID.UTF8String, szUser);
    
    NSString *userName = OCSTR(szUser);
    if (userName.length <= 0) {
        userName = @"admin";
    }
    
    char cfg[1024];
    sprintf(cfg, "{ \"Name\" : \"SetNewPassword\", \"SessionID\" : \"0x00000002\", \"SetNewPassword\" : {\"NewPassword\" : \"%s\",\"UserName\" : \"%s\"} }",[password UTF8String],[userName UTF8String]);
    const char *szCommand = "SetNewPassword";
    Fun_DevConfigJson_NotLoginPtl(self.msgHandle, [self.devID UTF8String], szCommand, (char *)cfg, 1650, -1, 0, 15000,0,0);

}

- (int)addRequestSeq:(NSString *)devID{
    NSNumber *number = [self.dicRequestSeq objectForKey:devID];
    if (!number) {
        int count = (int)self.dicRequestSeq.allKeys.count + 1;
        [self.dicRequestSeq setObject:[NSNumber numberWithInt:count] forKey:devID];
        
        return count;
    }else{
        return [number intValue];
    }
}

- (NSString *)findDevIDFromSeq:(int)seq{
    NSArray *keys = self.dicRequestSeq.allKeys;
    for (int i = 0; i < keys.count; i++) {
        NSNumber *number = [self.dicRequestSeq objectForKey:[keys objectAtIndex:i]];
        if (number && [number intValue] == seq) {
            return [keys objectAtIndex:i];
        }
    }
    
    return @"";
}

//MARK: SDKCallBack
- (void)baseOnFunSDKResult:(MsgContent *)msg{
    switch (msg->id) {
        case EMSG_DEV_CONFIG_JSON_NOT_LOGIN:
        {
            if (strcmp(msg->szStr, "GetSafetyAbility") == 0 && msg->param1 >= 0){//获取能力集
                char *result = (char *)msg->pObject;
                if (result == nil || strlen(result) == 0) {
                    return;
                }
                
                NSData *resultData = [NSData dataWithBytes:result length:strlen(result)];
                if (resultData == nil) {
                    return;
                }
                
                NSError *error;
                NSMutableDictionary *socketInfoDic = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:resultData options:NSJSONReadingMutableLeaves error:&error];
                if ([[socketInfoDic allKeys] containsObject:@"GetSafetyAbility"]
                    ) {
                    NSDictionary *GetSafetyDic = [socketInfoDic objectForKey:@"GetSafetyAbility"];
                    int questionAbility = [[GetSafetyDic objectForKey:@"Question"] intValue];
                    int verifyQRCodeAbility = [[GetSafetyDic objectForKey:@"VerifyQRCode"] intValue];
                    int SetResetUser = -1;
                    if ([GetSafetyDic objectForKey:@"SetResetUser"]) {
                        SetResetUser = [[GetSafetyDic objectForKey:@"SetResetUser"] intValue];
                    }
                    
                    BOOL supportRetrievePassword = NO;
                    if (questionAbility == 1 ||
                        verifyQRCodeAbility == 1) {
                        supportRetrievePassword = YES;
                    }
                    
                    NSString *devID = [self findDevIDFromSeq:msg->seq];
                    if (self.getAbilityCallBack) {
                        self.getAbilityCallBack(devID,supportRetrievePassword, questionAbility, verifyQRCodeAbility,SetResetUser);
                    }
                }
            }else if (strcmp(msg->szStr, "GetSafetyQuestion") == 0){//获取问题列表
                if (msg->param1 >= 0) {
                    char *result = (char *)msg->pObject;
                    if (result == nil || strlen(result) == 0) {
                        if (self.getQuestionCallBack) {
                            self.getQuestionCallBack(-99999, @"", @"");
                        }
                        return;
                    }

                    NSData *resultData = [NSData dataWithBytes:result length:strlen(result)];
                    if (resultData == nil) {
                        if (self.getQuestionCallBack) {
                            self.getQuestionCallBack(-99999, @"", @"");
                        }
                        return;
                    }

                    NSError *error;
                    NSMutableDictionary *safetyQuestionDic = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:resultData options:NSJSONReadingMutableLeaves error:&error];
                    NSDictionary *dic = [safetyQuestionDic objectForKey:@"GetSafetyQuestion"];
                    if (![dic isKindOfClass:[NSNull class]] && [[dic allKeys] containsObject:@"Question"]) {
                        NSArray *localSafetyQuestionArray = [dic objectForKey:@"Question"];
                        if (localSafetyQuestionArray.count <= 1) {
                            if (self.getQuestionCallBack) {
                                self.getQuestionCallBack(-99999, @"", @"");
                            }
                            return;
                        }
                        NSString *question1 = [[[safetyQuestionDic objectForKey:@"GetSafetyQuestion"] objectForKey:@"Question"] objectAtIndex:0];
                        NSString *question2 = [[[safetyQuestionDic objectForKey:@"GetSafetyQuestion"] objectForKey:@"Question"] objectAtIndex:1];
                        if ([question1 isKindOfClass:[NSNull class]]) {
                            question1 = @"";
                        }
                        if ([question2 isKindOfClass:[NSNull class]]) {
                            question2 = @"";
                        }
                        if (question1.length > 0 && question2.length > 0) {
                            if (self.getQuestionCallBack) {
                                self.getQuestionCallBack(msg->param1, question1, question2);
                            }
                        }else{
                            if (self.getQuestionCallBack) {
                                self.getQuestionCallBack(-99999, @"", @"");
                            }
                        }
                    }else{
                        if (self.getQuestionCallBack) {
                            self.getQuestionCallBack(-99999, @"", @"");
                        }
                    }
                }else{
                    if (self.getQuestionCallBack) {
                        self.getQuestionCallBack(msg->param1, @"", @"");
                    }
                }
            }else if (strcmp(msg->szStr, "CheckSafetyAnswer") == 0){//验证问题
                if (self.checkAnswerCallBack) {
                    self.checkAnswerCallBack(msg->param1);
                }
            }else if (strcmp(msg->szStr, "SetNewPassword") == 0){//重置密码回调
                if (self.resetPasswordCallBack) {
                    self.resetPasswordCallBack(msg->param1);
                }
            }else if (strcmp(msg->szStr, "GetVerifyQRCode") == 0){//获取设备二维码
                if (msg->param1 >= 0) {
                    char *result = (char *)msg->pObject;
                    if (result == nil || strlen(result) == 0) {
                        if (self.getVerificationCodeCallBack) {
                            self.getVerificationCodeCallBack(-99999,@"",@"");
                        }
                        return;
                    }
                    
                    NSData *resultData = [NSData dataWithBytes:result length:strlen(result)];
                    if (resultData == nil) {
                        if (self.getVerificationCodeCallBack) {
                            self.getVerificationCodeCallBack(-99999,@"",@"");
                        }
                        return;
                    }
                    
                    NSError *error;
                    NSMutableDictionary *socketInfoDic = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:resultData options:NSJSONReadingMutableLeaves error:&error];
                    NSDictionary *getVerifyQRCodeDic = [socketInfoDic objectForKey:@"GetVerifyQRCode"];
                    
                    if ([[getVerifyQRCodeDic allKeys] containsObject:@"VerifyQRCode"]) {
                        NSString *code = [[getVerifyQRCodeDic objectForKey:@"VerifyQRCode"] objectForKey:@"Text"];
                        [self dealWithScanerCode:code autoTip:YES];
                    }else{
                        if (self.getVerificationCodeCallBack) {
                            self.getVerificationCodeCallBack(-99999,@"",@"");
                        }
                    }
                }else{
                    if (self.getVerificationCodeCallBack) {
                        self.getVerificationCodeCallBack(msg->param1,@"",@"");
                    }
                }
            }else if(strcmp(msg->szStr, "CheckVerifyCode") == 0){//验证验证码
                if (self.checkVerificationCodeCallBack) {
                    self.checkVerificationCodeCallBack(msg->param1);
                }
            }
        }
            break;
        default:
            break;
    }
}

- (NSMutableDictionary *)dicRequestSeq{
    if (!_dicRequestSeq) {
        _dicRequestSeq = [NSMutableDictionary dictionaryWithCapacity:0];
    }
    
    return _dicRequestSeq;
}

@end
