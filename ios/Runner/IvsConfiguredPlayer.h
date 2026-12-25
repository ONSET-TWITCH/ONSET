#import <AmazonIVSPlayer/AmazonIVSPlayer.h>

NS_ASSUME_NONNULL_BEGIN

IVSPlayer *IvsMakeConfiguredPlayer(BOOL speedUpCatchUp,
                                   NSNumber *_Nullable minBufferSeconds,
                                   NSNumber *_Nullable minBufferCeilingSeconds);

NS_ASSUME_NONNULL_END
