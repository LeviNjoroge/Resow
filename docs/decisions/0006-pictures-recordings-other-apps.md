# 0006: Packages for pictures, voice notes and other apps

27 December 2026. Versions and dates were checked on pub.dev on that day. All support Android and the web, and none is marked discontinued.

| Package | Version | Released | Licence | Used for |
| --- | --- | --- | --- | --- |
| record | 7.2.0 | 11 Nov 2026 | BSD-3 | The microphone |
| audioplayers | 6.8.1 | 27 Jun 2026 | MIT | Playing a voice note from memory |
| image_picker | 1.2.4 | 6 Oct 2026 | Apache-2.0 and BSD-3 | The system's own picture chooser |
| image | 4.15.1 | 26 Dec 2026 | MIT | Writing the small JPEG |
| url_launcher | 6.3.3 | 2 Oct 2026 | BSD-3 | Call, Message, Directions and links |

Each sits behind a small provider in `lib/core/device/`, so tests use a stand-in and a package can be changed in one place.

## Voice notes

- On Android the sound is streamed into memory (AAC) and then stored in the encrypted database. A file would lie on the phone unlocked. In a browser the package gives an address of a sound in memory, which is read and let go.
- The microphone is asked for the first time someone records, after a sentence that says why. `RECORD_AUDIO` is the only permission added.
- Recording stops after five minutes, and when the app is no longer in front.
- A recording made before Save waits in the `media` table under a name that starts with `draft.`, so it outlives a closed app like typed words do, without a schema change. Saving the visit joins the two in the same step.

## Pictures

- The system shows the chooser, so the app sees only the picture that was chosen, and needs no permission for photos or the camera.
- The picture is drawn afresh at 512 px or less. Nothing the camera wrote into the file, such as the place, comes along. The copy that Android's chooser makes is deleted.

## Other apps

Call and Message pass on only the number. Directions passes on only the pin, or the words about the place when there is no pin, and never a name. In a browser it opens Google Maps, or Apple Maps on an iPhone, so that company then learns the place. It happens only when someone taps Directions.

## Tap to record is off

Holding a button is hard or impossible for some people, so a tap can start and stop a recording instead. It is built and tested but off (`tapToRecordProvider`), because the privacy policy and the microphone question both say that Resow records only while the button is held. Turn it on once those words are changed.
