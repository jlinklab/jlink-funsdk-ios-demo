//
//  DeviceRetrievePasswordManager.h
//   
//
//  Created by Tony Stark on 2021/10/8.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FunSDKBaseObject.h"

NS_ASSUME_NONNULL_BEGIN

/*
 找回密码管理器 NVR或者普通IPC都可能支持
 能力判断：Fun_DevConfigJson_NotLoginPtl(SELF, "DevID", "GetSafetyAbility", NULL, 1650, -1, 0, 15000,0,1);
 请求：
 {
     "Name" : "GetSafetyAbility"
 }
  
 回复：
 {
     "Name" : "GetSafetyAbility",
     "GetSafetyAbility" : {
         "Question" : 1,
         "VerifyQRCode" : 1
         "SetResetUser" : 1
     }
     "Ret" : 100
 }
 回复参数说明：
 "Question" ： 0：不支持该功能  1：支持该功能   2：支持该功能，但问题未设置
 "VerifyQRCode" ： 0：不支持该功能  1：支持该功能   2：支持该功能，但没有处于局域网环境，该功能不能使用
 "SetResetUser" :  0: 只支持对admin用户重置密码 1: 支持任意用户重置密码
 
 获取安全问题：
 请求：
 {
     "Name" : "GetSafetyQuestion"
 }
  
 回复：
 {
     "Name" : "GetSafetyQuestion",
     "GetSafetyQuestion" : {
         "Question" : [
             "你父亲的电话号码是多少？",
             "你的QQ号是多少？"
         ]
     }
     "Ret" : 100
 }
 
 验证安全问题：
 请求：
 {
     "Name" : "CheckSafetyAnswer",
     "CheckSafetyAnswer" : {
         "Answer" : [
             "12345678901",
             "123456789"
         ]
     }
 }
  
 回复：
 {
     "Name" : "CheckSafetyAnswer",
     "Ret" : 100
 }
 返回值：    100：成功   219：验证次数超过限制，需重启设备再尝试    220：答案错误
 
 设置新密码：
 请求：
 {
     "Name" : "SetNewPassword",
     "SetNewPassword" : {
         "NewPassword" : "1"
     }
 }
  
 回复：
 {
     "Name" : "SetNewPassword",
     "Ret" : 100
 }
 
 二维码验证码找回
 获取带有设备信息的二维码
 请求：
 {
     "Name" : "GetVerifyQRCode"
 }
  
 回复：
 {
     "Name" : "GetVerifyQRCode",
     "GetVerifyQRCode" : {
         "VerifyQRCode" : {
             "size" : 41,
             "code" : "0x0E4EC47FEAD283FD65760862EDD3F641A4202DBA4A8CA5DBA28837565FE08E4E7F555555AE4C018051FF41007A62E6333031300BF5F1C0A74A6D38D9092CFDA22617D1057FCA2A93D903647BA45EC20FAAEB3B26750A966B7F2F3654A3A73BD4F6ADED3B96B8B0DA6F14DB128590FEC749AA1BA7E10289574011064CD592584CA3EED45697FFD8F62599E1E02F56484EB9D51F47CC3A76398E3CCBD08ED1A3CB998062DE9AD15E79D23200BF01FEE25008D6E1508FA58C72FA6385D9310BBFFB17514AC184C6D43F22E40420F78B7FBC00002CFF"
         }
     },
     "Ret" : 100
 }
 
 验证验证码
 请求：
 {
     "Name" : "CheckVerifyCode",
     "CheckVerifyCode" : {
         "VerifyCode" : "130514"
     }
 }
  
 回复：
 {
     "Name" : "CheckVerifyCode",
     "Ret" : 100
 }
 返回值：100：成功   221：验证次数超过限制，需重启设备再尝试    222：验证码错误
 
 */

typedef void (^RetrievePasswordManagerGetAbilityCallBack)(NSString *devID,BOOL support,int questionAbility,int QRCodeAbility,int SetResetUser);
typedef void (^RetrievePasswordManagerGetQuestionCallBack)(int result,NSString *question1,NSString *question2);
typedef void (^RetrievePasswordManagerCheckQuestionAnswerCallBack)(int result);
typedef void (^RetrievePasswordManagerGetVerificationCodeCallBack)(int result,NSString *code,NSString *codeTip);
typedef void (^RetrievePasswordManagerCheckVerificationCodeCallBack)(int result);
typedef void (^RetrievePasswordManagerResetPasswordCallBack)(int result);

@interface DeviceRetrievePasswordManager : FunSDKBaseObject

@property (nonatomic,copy) RetrievePasswordManagerGetAbilityCallBack getAbilityCallBack;
@property (nonatomic,copy) RetrievePasswordManagerGetQuestionCallBack getQuestionCallBack;
@property (nonatomic,copy) RetrievePasswordManagerCheckQuestionAnswerCallBack checkAnswerCallBack;
@property (nonatomic,copy) RetrievePasswordManagerGetVerificationCodeCallBack getVerificationCodeCallBack;
@property (nonatomic,copy) RetrievePasswordManagerCheckVerificationCodeCallBack checkVerificationCodeCallBack;
@property (nonatomic,copy) RetrievePasswordManagerResetPasswordCallBack resetPasswordCallBack;

//MARK: 获取找回密码能力
- (void)requestRetrievePasswordAbility:(NSString *)devID completed:(RetrievePasswordManagerGetAbilityCallBack)callBack;
//MARK: 获取安全问题
- (void)requestQuestion:(NSString *)devID completed:(RetrievePasswordManagerGetQuestionCallBack)callBack;
//MARK: 验证安全问题
- (void)checkQuestionAnswers:(NSArray *)arrayAnswers devID:(NSString *)devID completed:(RetrievePasswordManagerCheckQuestionAnswerCallBack)callBack;
//MARK: 获取验证码
- (void)requestVerificationCode:(NSString *)devID completed:(RetrievePasswordManagerGetVerificationCodeCallBack)callBack;
//MARK: 扫码方式获取验证码
- (void)requestScanVerificationCode:(NSString *)scanCode completed:(RetrievePasswordManagerGetVerificationCodeCallBack)callBack;

//MARK: 验证验证码
- (void)checkCode:(NSString *)code devID:(NSString *)devID completed:(RetrievePasswordManagerCheckVerificationCodeCallBack)callBack;
//MARK: 重置密码
- (void)resetPassword:(NSString *)password completed:(RetrievePasswordManagerResetPasswordCallBack)callBack;

@end

NS_ASSUME_NONNULL_END
