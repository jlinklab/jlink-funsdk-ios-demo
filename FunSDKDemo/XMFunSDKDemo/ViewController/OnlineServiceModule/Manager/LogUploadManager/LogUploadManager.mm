
//
//  LogUploadManager.m
//  XWorld_General
//
//  Created by Megatron on 2019/10/18.
//  Copyright © 2019 xiongmaitech. All rights reserved.
//

#import "LogUploadManager.h"
#import <sys/utsname.h>
#import <SSZipArchive/SSZipArchive.h>
#import "NSData+Archive.h"

// 拼接字符串
static NSString *boundaryStr = @"------------------------------dd2fd069fde9";   // 分隔字符串
static NSString *randomIDStr = @"XMLog";           // 本次上传标示字符串
static NSString *uploadID = @"upload";              // 上传(php)脚本中，接收文件字段

#define kUploadHost @"https://logsvr.xmcsrv.net"  //请替换实际域名

@interface LogUploadManager ()<NSURLSessionDelegate>

@end
@implementation LogUploadManager
// MARK: 单例对象
+ (instancetype)shareInstance{
    static LogUploadManager *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[LogUploadManager alloc] init];
    });
    return manager;
}

- (void)beginUploadLogDescription:(NSString *)description logEnable:(BOOL)logEnable questionType:(NSString *)questionType completion:(void (^)(BOOL complete))completion{
    
    NSString *random = @"XM";
    for (int i = 0; i < 10; i++) {
        random = [random stringByAppendingFormat:@"%i",arc4random()%9];
    }

    boundaryStr  = [NSString stringWithFormat:@"------------------------------%@",random];
    
    NSArray *pathArray = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *path = [pathArray lastObject];
    path = [path stringByAppendingPathComponent:@"log.txt"];
    
    //判断日志文件是否存在
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if (![fileManager fileExistsAtPath:path]) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    
    NSData *logData = [NSData dataWithContentsOfFile:path];
    NSString *zipString = [[NSString alloc] initWithData:logData encoding:NSUTF8StringEncoding];
    if (zipString == nil) {
        zipString = [[NSString alloc] initWithData:[self replaceNoUtf8:logData] encoding:NSUTF8StringEncoding];
    }
    
    NSData *data = [zipString dataUsingEncoding:NSUTF8StringEncoding];
    logData = [data gzipDeflate];
    if (!logData) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *strName = [NSString stringWithCString: systemInfo.machine encoding:NSASCIIStringEncoding];
    NSString *strSysName = [[UIDevice currentDevice] systemName];
    NSString *strSysVersion = [[UIDevice currentDevice] systemVersion];

    //app应用相关信息的获取
    NSDictionary *dicInfo = [[NSBundle mainBundle] infoDictionary];
    NSString *strAppName = [dicInfo objectForKey:@"CFBundleDisplayName"];
    NSString *strAppBundleID = [dicInfo objectForKey:@"CFBundleIdentifier"];
    NSString *strAppVersion = [dicInfo objectForKey:@"CFBundleShortVersionString"];
        
    NSString *userName = [[LoginShowControl getInstance] getLoginUserId];
    if (userName == nil) {
        userName = @"";
    }
     
    NSString *urlString = [NSString stringWithFormat:@"%@/upload?os=%@&os_ver=%@&model=%@&app_name=%@&bundle_id=%@&app_ver=%@&user_id=%@&desc=%@&ques_type=%@",kUploadHost,strSysName,strSysVersion,strName,strAppName,strAppBundleID,strAppVersion,userName,description,questionType];
    
    NSString *encodedString = (__bridge NSString *)
    CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
    (CFStringRef)urlString,
    (CFStringRef)@"!$&'()*+,-./:;=?@_~%#[]",
    NULL,
    kCFStringEncodingUTF8);

    //1.创建会话对象
    NSURLSession *session = [NSURLSession sharedSession];
    
    NSURL *url = [NSURL URLWithString:encodedString];
    
    NSString *topStr = [self topStringWithMimeType:@"application/octet-stream" uploadFile:@"XMLog.zip"];
    NSString *bottomStr = [self bottomString];
        
    NSMutableData *dataM = [NSMutableData data];
    [dataM appendData:[topStr dataUsingEncoding:NSUTF8StringEncoding]];
    [dataM appendData:logData];
    [dataM appendData:[bottomStr dataUsingEncoding:NSUTF8StringEncoding]];
        
    // 1. Request
    NSMutableURLRequest *mutableRequest = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:15.0f];
        
    // 2> 设置Request的头属性
    mutableRequest.HTTPBody = dataM;
    mutableRequest.HTTPMethod = @"POST";
        
        // 3> 设置Content-Length
    NSString *strLength = [NSString stringWithFormat:@"%ld", (long)dataM.length];
    [mutableRequest setValue:strLength forHTTPHeaderField:@"Content-Length"];
        
    // 4> 设置Content-Type
    NSString *strContentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", boundaryStr];
    [mutableRequest setValue:strContentType forHTTPHeaderField:@"Content-Type"];

    NSURLSessionUploadTask *task = [session uploadTaskWithRequest:mutableRequest fromData:nil completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (data == nil) {
            if (completion) {
                completion(NO);
            }
            return ;
        }
        
        NSString *str = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        str = [str stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        
        if ([[str lowercaseString] isEqualToString:@"success"]) {
            if (completion) {
                completion(YES);
            }
        }else{
            if (completion) {
                completion(NO);
            }
        }
    }];
    [task resume];
}

- (void)beginUploadLogDestURL:(NSString *)destURL description:(NSString *)description logEnable:(BOOL)logEnable questionType:(NSString *)questionType completion:(void (^)(BOOL complete))completion{

    NSString *random = @"XM";
    for (int i = 0; i < 10; i++) {
        random = [random stringByAppendingFormat:@"%i",arc4random()%9];
    }
    boundaryStr  = [NSString stringWithFormat:@"------------------------------%@",random];
    NSArray *pathArray = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *path = [pathArray lastObject];
    path = [path stringByAppendingPathComponent:@"log.txt"];
    // 判断日志文件是否存在
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if (![fileManager fileExistsAtPath:path]) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    // 创建压缩文件路径
    NSString *zipFilePath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"CZUpload.zip"];
    // 压缩
    BOOL success = [SSZipArchive createZipFileAtPath:zipFilePath withFilesAtPaths:@[path]];
    if (!success) {
        if (completion) {completion(NO);}
        return;
    }
    NSData *logData = [NSData dataWithContentsOfFile:zipFilePath];
    [[NSFileManager defaultManager] removeItemAtPath:zipFilePath error:nil];
    // 1.创建会话对象
    NSURLSession *session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:self delegateQueue:[NSOperationQueue mainQueue]];
    NSURL *url = [NSURL URLWithString:destURL];
    // 1. Request
    NSMutableURLRequest *mutableRequest = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:15.0f];
    // 2> 设置Request的头属性
    [mutableRequest setValue:@"application/x-zip-compressed" forHTTPHeaderField:@"Content-Type"];
    [mutableRequest setHTTPBody:logData];
    mutableRequest.HTTPMethod = @"PUT";
    NSURLSessionUploadTask *task = [session uploadTaskWithRequest:mutableRequest fromData:nil completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!data) {
            if (completion) {completion(NO);}
            return ;
        }
        NSString *str = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        str = [str stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        if ([str isEqualToString:@""] || [[str lowercaseString] isEqualToString:@"success"]) {
            if (completion) {completion(YES);}
        }else{
            if (completion) {completion(NO);}
        }
    }];
    [task resume];
}
#pragma mark - NSURLSessionDelegate
- (void)URLSession:(NSURLSession *)session didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler{
    /* 信任所有证书*/
    if([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]){
        NSURLCredential *credential = [NSURLCredential credentialForTrust:challenge.protectionSpace.serverTrust];
        if(completionHandler)
            completionHandler(NSURLSessionAuthChallengeUseCredential,credential);
    }
}

#pragma mark -
- (NSString *)topStringWithMimeType:(NSString *)mimeType uploadFile:(NSString *)uploadFile
{
    NSMutableString *strM = [NSMutableString string];
    
    [strM appendFormat:@"--%@\r\n", boundaryStr];
    [strM appendFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"%@\"\r\n", uploadID, uploadFile];
    [strM appendFormat:@"Content-Type: %@\r\n\r\n", mimeType];
    
    return [strM copy];
}
 
- (NSString *)bottomString
{
    NSMutableString *strM = [NSMutableString string];
    
    [strM appendFormat:@"\r\n--%@--\r\n", boundaryStr];
    
    return [strM copy];
}

- (NSData *)replaceNoUtf8:(NSData *)data
{
    char aa[] = {'A','A','A','A','A','A'}; //utf8最多6个字符，当前方法未使用
    NSMutableData *md = [NSMutableData dataWithData:data];
    int loc = 0;
    while (loc < [md length])
    {
        char buffer;
        [md getBytes:&buffer range:NSMakeRange(loc, 1)];
        if ((buffer & 0x80) == 0) //0xxx xxxx 1个Byte
        {
            loc++;
            continue;
        }
        else if ((buffer & 0xE0) == 0xC0) //110x xxxx 2个Byte
        {
            loc++; //此处可能越界，要判断
            if (loc >= md.length) { //此时的buffer已经是最后一个Byte
                loc--;
                //非法字符，将这个字符（一个byte）替换为A
                [md replaceBytesInRange:NSMakeRange(loc, 1) withBytes:aa length:1];
                break;
            }
            [md getBytes:&buffer range:NSMakeRange(loc, 1)];
            if ((buffer & 0xC0) == 0x80) //10xx xxxx 第2个Byte
            {
                loc++;
                continue;
            }
            loc--;
            //非法字符，将这个字符（一个byte）替换为A
            [md replaceBytesInRange:NSMakeRange(loc, 1) withBytes:aa length:1];
            loc++;
            continue;
        }
        else if ((buffer & 0xF0) == 0xE0) //1110 xxxx 3个Byte
        {
            loc++; //此处可能越界，要判断
            if (loc >= md.length) { //此时的buffer已经是最后一个Byte
                loc--;
                //非法字符，将这个字符（一个byte）替换为A
                [md replaceBytesInRange:NSMakeRange(loc, 1) withBytes:aa length:1];
                break;
            }
            [md getBytes:&buffer range:NSMakeRange(loc, 1)];
            if ((buffer & 0xC0) == 0x80) //10xx xxxx 第2个Byte
            {
                loc++; //此处可能越界，要判断
                if (loc >= md.length) { //此时的buffer已经是最后一个Byte
                    loc--;
                    //非法字符，将这个字符（一个byte）替换为A
                    [md replaceBytesInRange:NSMakeRange(loc, 1) withBytes:aa length:1];
                    break;
                }
                [md getBytes:&buffer range:NSMakeRange(loc, 1)];
                if ((buffer & 0xC0) == 0x80) //10xx xxxx 第3个Byte
                {
                    loc++;
                    continue;
                }
                loc--;
            }
            loc--;
            //非法字符，将这个字符（一个byte）替换为A
            [md replaceBytesInRange:NSMakeRange(loc, 1) withBytes:aa length:1];
            loc++;
            continue;
        }
        else
        {
            //非法字符，将这个字符（一个byte）替换为A
            [md replaceBytesInRange:NSMakeRange(loc, 1) withBytes:aa length:1];
            loc++;
            continue;
        }
    }
    
    return md;
}

@end

