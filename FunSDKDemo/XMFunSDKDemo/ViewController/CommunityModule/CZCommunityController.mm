//
//  CZCommunityController.m
//  FunSDKDemo
//
//  Created by coderxxy on 2025/4/30.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "CZCommunityController.h"
#import "CZCommunityPresenter.h"

NSString * const webDomainUrl = @"https://jlink-h5.xmcsrv.net/viot/prd/vid_square";
#define Community_AlbumId  @"产品开发运营平台-视频广场-相册id"   //见“产品开发运营平台-视频广场-相册id” 或联系客服咨询


@interface CZCommunityController ()

/** WKWebView */
@property (nonatomic, strong) WKWebView *mainWeb;
/** WKWebViewConfiguration */
@property (nonatomic, strong) WKWebViewConfiguration *webConfig;

/** CZCommunityPresenter */
@property (nonatomic, strong) CZCommunityPresenter *webPresenter;

/** NSArray */
@property (nonatomic, strong) NSArray *arrActions;

@end

@implementation CZCommunityController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self webSubviewsLayout];
    [self loadWebAction];
    [self addWebMsgHandler];
}
// TODO: webSubviewsLayout
- (void)webSubviewsLayout
{
    if (@available(iOS 11.0, *)) {
        self.mainWeb.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    else{
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    self.navigationController.navigationBar.translucent = NO;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    //
    [self.view addSubview:self.mainWeb];
    [self.mainWeb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.bottom.trailing.equalTo(self.view);
    }];
}
// TODO: loadWebAction
- (void)loadWebAction
{
    NSString *userId = [[LoginShowControl getInstance] getLoginUserId];
    NSString *urlStr = [NSString stringWithFormat:@"%@/?albumId=%@&userId=%@", webDomainUrl,Community_AlbumId,userId];
    NSURL *reqUrl = [NSURL URLWithString:urlStr];
    NSURLRequest *urlReq = [NSURLRequest requestWithURL:reqUrl cachePolicy:NSURLRequestReloadIgnoringCacheData timeoutInterval:1.0];
    [self.mainWeb loadRequest:urlReq];
}
// TODO: 注册方法
- (void)addWebMsgHandler
{
    self.arrActions = @[videoSquareShare, videoSquareDownload, clickPlayVideoAction, backAction, getDeviceStatusBarHeight];
    for (NSString *action in self.arrActions) {
        [self.mainWeb.configuration.userContentController addScriptMessageHandler:(id<WKScriptMessageHandler>)self.webPresenter name:action];
    }
}
// TODO: 移除注册的方法
- (void)removeWebMsgHandler
{
    for (NSString *action in self.arrActions) {
        [self.mainWeb.configuration.userContentController removeScriptMessageHandlerForName:action];
    }
}
//MARK: 下拉刷新
- (void)pullDownRequestURL{
    [self.mainWeb reload];
}
// TODO: WKWebView
- (WKWebView *)mainWeb
{
    if (!_mainWeb) {
        _mainWeb = [[WKWebView alloc] initWithFrame:CGRectZero configuration:self.webConfig];
        _mainWeb.UIDelegate = (id<WKUIDelegate>)self.webPresenter;
        _mainWeb.navigationDelegate = (id<WKNavigationDelegate>)self.webPresenter;
        _mainWeb.scrollView.showsVerticalScrollIndicator = NO;
    }
    return _mainWeb;
}
// TODO: WKWebViewConfiguration
- (WKWebViewConfiguration *)webConfig
{
    if (!_webConfig) {
        _webConfig = [[WKWebViewConfiguration alloc] init];
        WKUserContentController *userController = [[WKUserContentController alloc] init];
        _webConfig.userContentController = userController;
    }
    return _webConfig;
}
// TODO: webPresenter
- (CZCommunityPresenter *)webPresenter
{
    if (!_webPresenter) {
        _webPresenter = [[CZCommunityPresenter alloc] init];
        _webPresenter.wkWebView = self.mainWeb;
    }
    return _webPresenter;
}

- (void)dealloc
{
    [self removeWebMsgHandler];
}

@end
