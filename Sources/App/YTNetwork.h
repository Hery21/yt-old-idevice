#import <Foundation/Foundation.h>

@class YTVideoPage;

/// Sends a request. Calls `completion` once, on the main queue, with either data or an error.
/// Any answer but HTTP 200 is an error.
void YTSend(NSURLRequest *request, void (^completion)(NSData *data, NSError *error));

/// Like YTSend, but gives the data of any answer. Google explains its refusals there.
void YTSendForAnyAnswer(NSURLRequest *request, void (^completion)(NSData *data, NSError *error));

/// Loads a page of videos, and reads it off the main thread. Otherwise like YTSend.
void YTLoadVideoPage(NSURLRequest *request, void (^completion)(YTVideoPage *page, NSError *error));
