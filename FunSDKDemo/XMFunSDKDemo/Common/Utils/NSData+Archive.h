//
//  NSData+Archive.h
//  XWorld_General
//
//  Created by Megatron on 2019/10/21.
//  Copyright © 2019 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSData (Archive)

//MARK: - ZLIB
- (NSData *__nullable) zlibInflate;
- (NSData *__nullable) zlibDeflate;

//MARK: - GZIP
- (NSData *__nullable) gzipInflate;
- (NSData *__nullable) gzipDeflate;

@end

NS_ASSUME_NONNULL_END
