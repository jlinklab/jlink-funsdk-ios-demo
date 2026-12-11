//
//  StateDefine.h
//  XWorld
//
//  Created by Tony Stark on 2020/7/15.
//  Copyright © 2020 jftech. All rights reserved.
//

#ifndef StateDefine_h
#define StateDefine_h

typedef NS_ENUM(NSUInteger, REQ_STATE) {
    REQ_NONE,
    REQ_SUCCESS,
    REQ_FAILED,
};

typedef void(^RESCALLBACK)(REQ_STATE state,NSDictionary *info);

#endif /* StateDefine_h */

