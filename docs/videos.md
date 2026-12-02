# Video lessons

The list is in `assets/videos/videos.json`. It ships empty. Add entries, run
`flutter test`, then build the app again.

```json
{
  "videos": [
    {
      "level": "A1",
      "title": { "en": "Daily routines", "bn": "দৈনন্দিন রুটিন" },
      "url": "https://www.youtube.com/watch?v=VIDEO_ID_HERE"
    }
  ]
}
```

- `level`: `A0`, `A1`, `A2`, `B1`, `B2` or `C1`.
- `title.bn` is optional.
- `url`: a video link (`watch?v=`, `youtu.be/`, `shorts/`, `live/`) or a
  playlist link (`youtube.com/playlist?list=PL...`). A test rejects other links.

Watch each video fully before adding it. Check that it suits your learners and
that it plays inside the app: an owner can block embedding, make a video private
or delete it at any time.

The **Open YouTube** button on the Video lessons screen works without any
entries. It searches YouTube for the learner's level. Those results are not
checked by the publisher.

## YouTube's rules

The app uses YouTube's official IFrame player. Keep it that way:

- Do not download videos, block ads, or play them in the background.
- Do not draw anything over the player or change its controls.
- Keep the player at least 200 by 200 pixels, and do not autoplay.
- The app identifies itself as `https://<application ID>`. If the application ID
  changes, change `youTubeClientId` in `player_page.dart` too (a test checks it).

See the [required minimum
functionality](https://developers.google.com/youtube/terms/required-minimum-functionality)
and YouTube's API terms, and check them again before publishing.

Full screen is turned off because the web view does not support it. "Open in
YouTube" gives full screen.
