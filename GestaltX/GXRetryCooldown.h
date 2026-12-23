// SPDX-License-Identifier: GPL-3.0-only
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
/// Decides when a failed splork request may be sent again. A path the daemon
/// answered for and refused only blocks itself; a daemon that never answered
/// blocks every path, because any request would stall the same way.
/// Not thread-safe: callers hold the splork lock.
@interface GXRetryCooldown : NSObject
- (instancetype)initWithInterval:(NSTimeInterval)interval NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// YES while the daemon as a whole is cooling down.
- (BOOL)blocksServiceAtDate:(NSDate *)now;
/// YES while this path was recently refused by a daemon that did answer.
- (BOOL)blocksPath:(NSString *)path atDate:(NSDate *)now;
- (void)recordFailureForPath:(NSString *)path serviceAnswered:(BOOL)answered atDate:(NSDate *)now;
- (void)reset;
@end
NS_ASSUME_NONNULL_END
