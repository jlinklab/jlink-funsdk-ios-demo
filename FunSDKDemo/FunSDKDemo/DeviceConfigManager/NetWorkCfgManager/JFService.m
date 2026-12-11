//
//  JFService.m
//  JFFoundation
//
//  Created by coderXY on 2023/9/9.
//

#import "JFService.h"
#import <CommonCrypto/CommonDigest.h>
#import "EncrypManager.h"
@interface JFService ()
@end

@implementation JFService

+ (NSString *)secretKeyWithAppSecret:(id)appSecret timeMillis:(NSString *)timeMillis
{
    NSString *secretKey = @"";
    if (timeMillis.length > 2) {
        secretKey = [timeMillis substringFromIndex:timeMillis.length / 2];
    }
    secretKey = [secretKey stringByAppendingString:appSecret];
    if (secretKey.length >= 16) {
        secretKey = [secretKey substringToIndex:16];
    }
    return secretKey;
}


//MARK: APP通用解密
+ (NSString *)decodeAesWithString:(NSString *)str secretKey:(NSString *)key{
    if (!str) {
        return nil;
    }
    NSData *dest = [self dataFromHexString:str];
    NSString *base64Str = [dest base64EncodedStringWithOptions:NSDataBase64Encoding64CharacterLineLength];
    NSString *result = [EncrypManager decodeAesWithString:base64Str secretKey:key];
    return result;
}

+ (NSData *)dataFromHexString:(NSString *)string{
    NSMutableData *stringData = [[NSMutableData alloc] init];
    
    unsigned char whole_byte;
    char byte_chars[3] = {'\0','\0','\0'};
    int i;
    for (i=0; i < [string length] / 2; i++) {
        byte_chars[0] = [string characterAtIndex:i*2];
        byte_chars[1] = [string characterAtIndex:i*2+1];
        whole_byte = strtol(byte_chars, NULL, 16);
        [stringData appendBytes:&whole_byte length:1];
    }
    return stringData;
}


@end
