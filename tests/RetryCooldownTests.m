// SPDX-License-Identifier: GPL-3.0-only
// clang -fobjc-arc -framework Foundation -I GestaltX tests/RetryCooldownTests.m GestaltX/GXRetryCooldown.m -o /tmp/RetryCooldownTests && /tmp/RetryCooldownTests
#import <Foundation/Foundation.h>
#import "GXRetryCooldown.h"

static void require(BOOL condition, NSString *message) {
    if (!condition) { fprintf(stderr, "FAIL: %s\n", message.UTF8String); exit(1); }
}

int main(void) {
    @autoreleasepool {
        NSString *refused = @"/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles";
        NSString *appGroups = @"/private/var/mobile/Containers/Shared/AppGroup";
        NSDate *start = [NSDate dateWithTimeIntervalSinceReferenceDate:0];
        NSDate *during = [start dateByAddingTimeInterval:59];
        NSDate *after = [start dateByAddingTimeInterval:61];

        GXRetryCooldown *cooldown = [[GXRetryCooldown alloc] initWithInterval:60];
        require(![cooldown blocksServiceAtDate:start] && ![cooldown blocksPath:refused atDate:start], @"Nothing is blocked before a failure");

        [cooldown recordFailureForPath:refused serviceAnswered:YES atDate:start];
        require([cooldown blocksPath:refused atDate:during], @"A refused path cools down");
        require(![cooldown blocksPath:appGroups atDate:during], @"A refused path leaves other paths available");
        require(![cooldown blocksServiceAtDate:during], @"A refusal is not a service failure");
        require(![cooldown blocksPath:refused atDate:after], @"A refused path becomes available again");

        [cooldown recordFailureForPath:appGroups serviceAnswered:YES atDate:during];
        require([cooldown blocksPath:refused atDate:during] && [cooldown blocksPath:appGroups atDate:after], @"Paths cool down independently");

        [cooldown reset];
        require(![cooldown blocksPath:refused atDate:during] && ![cooldown blocksPath:appGroups atDate:after], @"Reset clears refused paths");

        [cooldown recordFailureForPath:refused serviceAnswered:NO atDate:start];
        require([cooldown blocksServiceAtDate:during], @"An unresponsive daemon blocks every request");
        require(![cooldown blocksServiceAtDate:after], @"The service cooldown expires");
        [cooldown recordFailureForPath:refused serviceAnswered:NO atDate:start];
        [cooldown reset];
        require(![cooldown blocksServiceAtDate:during], @"Reset clears the service cooldown");

        puts("Retry cooldown tests passed");
    }
    return 0;
}
