#import <Foundation/Foundation.h>

// Signing in to Google with a code typed on another device, to read the user's subscriptions.
// It only asks to read, and uses an OAuth client that the user has registered.

/// The user's OAuth client.
@interface YTGoogleClient : NSObject {
  @private
    NSString *_clientID;
    NSString *_secret;
}
@property (nonatomic, copy) NSString *clientID;
@property (nonatomic, copy) NSString *secret;
@end

/// Reads the file that Google's console offers for download. Nil if it is something else.
YTGoogleClient *YTGoogleClientFromFile(NSData *file);

/// What the user has to do to sign in.
@interface YTDeviceCode : NSObject {
  @private
    NSString *_deviceCode;
    NSString *_userCode;
    NSString *_address;
    double _interval;
    double _lifetime;
}
/// For YTTokenRequest. Not to be shown.
@property (nonatomic, copy) NSString *deviceCode;
@property (nonatomic, copy) NSString *userCode;
/// Where to type it, without "https://www.".
@property (nonatomic, copy) NSString *address;
/// Seconds to wait between two token requests.
@property (nonatomic) double interval;
/// Seconds until the code expires.
@property (nonatomic) double lifetime;
@end

NSURLRequest *YTDeviceCodeRequest(YTGoogleClient *client);
YTDeviceCode *YTDeviceCodeFromReply(NSData *reply, NSError **error);

NSURLRequest *YTTokenRequest(YTGoogleClient *client, NSString *deviceCode);
/// Nil with no error means: not yet, ask again.
NSString *YTAccessTokenFromReply(NSData *reply, NSError **error);

/// `pageToken` is nil for the first page.
NSURLRequest *YTSubscriptionsRequest(NSString *accessToken, NSString *pageToken);
/// Dictionaries with "id" and "name". `nextPageToken` is set to nil on the last page.
NSArray *YTSubscriptionsFromReply(NSData *reply, NSString **nextPageToken, NSError **error);

/// Ends the app's access. The token is of no use after that.
NSURLRequest *YTRevokeRequest(NSString *accessToken);
