//
//  CZCommunityPresenter.m
//  FunSDKDemo
//
//  Created by coderxxy on 2025/4/30.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "CZCommunityPresenter.h"
#import "CZCommunityPresenter+MessageHandler.h"


/** videoSquareShare */
NSString * const videoSquareShare = @"videoSquareShare";
/** videoSquareDownload */
NSString * const videoSquareDownload = @"videoSquareDownload";
/** clickPlayVideoAction */
NSString * const clickPlayVideoAction = @"clickPlayVideoAction";
/** backAction */
NSString * const backAction = @"backAction";
/// getDeviceStatusBarHeight
NSString * const getDeviceStatusBarHeight = @"getDeviceStatusBarHeight";

@interface CZCommunityPresenter ()<WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler>

@end

@implementation CZCommunityPresenter

- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message
{
    NSString *action = message.name;
    id body = message.body;
    NSString *url = nil;
    if ([body isKindOfClass:[NSDictionary class]]) {
        NSDictionary *bodyDic = body;
        if ([bodyDic[@"body"] isKindOfClass:[NSDictionary class]]) {
            NSDictionary *resultDic = bodyDic[@"body"];
            if ([resultDic isKindOfClass:[NSDictionary class]]) {
                url = resultDic[@"url"];
            }
        }
    }
    if ([action isEqualToString:videoSquareShare]) {             // 分享
        [self videoSquareShareWithUrlStr:url];
    }
    else if ([action isEqualToString:getDeviceStatusBarHeight])  // 传值给h5状态栏高度
    {
        [self getDeviceStatusBarHeightAction];
    }
    else if ([action isEqualToString:videoSquareDownload]){      // 下载
        [self videoSquareDownloadWithUrlStr:url];
    }
    else if ([action isEqualToString:clickPlayVideoAction]){     // 播发视频
        [self videoSquarePlayAction];
    }
    else if ([action isEqualToString:backAction]){               // 返回上一级
        [self videoSquareBackListAction];
    }
}

// 页面开始加载时调用
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation
{
}
// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error
{
}
// 当内容开始返回时调用
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation
{
    
}
// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation
{
}
//提交发生错误时调用
- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error
{
}
// 接收到服务器跳转请求即服务重定向时之后调用
//- (void)webView:(WKWebView *)webView didReceiveServerRedirectForProvisionalNavigation:(WKNavigation *)navigation
//{
//    
//}
// 根据WebView对于即将跳转的HTTP请求头信息和相关信息来决定是否跳转
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler
{
//    NSString *url = navigationAction.request.URL.absoluteString;
    NSString *absoluteString = [navigationAction.request.URL.absoluteString stringByRemovingPercentEncoding];
    
    NSLog(@"[cz] absoluteString:%@",absoluteString);
    if (!(navigationAction.targetFrame)) {
        decisionHandler(WKNavigationActionPolicyCancel);
        [webView loadRequest:navigationAction.request];
    }
    else{
        decisionHandler(WKNavigationActionPolicyAllow);
    }
}

// 根据客户端受到的服务器响应头以及response相关信息来决定是否可以跳转
- (void)webView:(WKWebView *)webView decidePolicyForNavigationResponse:(WKNavigationResponse *)navigationResponse decisionHandler:(void (^)(WKNavigationResponsePolicy))decisionHandler{
    NSString * urlStr = navigationResponse.response.URL.absoluteString;
    NSLog(@"当前跳转地址：%@",urlStr);
    //允许跳转
    decisionHandler(WKNavigationResponsePolicyAllow);
    //不允许跳转
    //decisionHandler(WKNavigationResponsePolicyCancel);
}

//进程被终止时调用
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView
{

}


@end
