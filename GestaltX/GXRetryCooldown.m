// SPDX-License-Identifier: GPL-3.0-only
#import "GXRetryCooldown.h"

@implementation GXRetryCooldown {
    NSTimeInterval _interval;
    NSDate *_serviceRetryDate;
    NSDictionary<NSString *, NSDate *> *_pathRetryDates;
}

- (instancetype)initWithInterval:(NSTimeInterval)interval {
    if ((self = [super init])) {
        _interval = interval;
        _pathRetryDates = @{};
    }
    return self;
}

- (BOOL)blocksServiceAtDate:(NSDate *)now {
    return _serviceRetryDate && [_serviceRetryDate compare:now] == NSOrderedDescending;
}

- (BOOL)blocksPath:(NSString *)path atDate:(NSDate *)now {
    NSDate *retryDate = _pathRetryDates[path];
    return retryDate && [retryDate compare:now] == NSOrderedDescending;
}

- (void)recordFailureForPath:(NSString *)path serviceAnswered:(BOOL)answered atDate:(NSDate *)now {
    NSDate *retryDate = [now dateByAddingTimeInterval:_interval];
    if (!answered) {
        _serviceRetryDate = retryDate;
        return;
    }
    NSMutableDictionary<NSString *, NSDate *> *updated = [_pathRetryDates mutableCopy];
    updated[path] = retryDate;
    _pathRetryDates = [updated copy];
}

- (void)reset {
    _serviceRetryDate = nil;
    _pathRetryDates = @{};
}
@end
