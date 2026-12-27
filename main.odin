package main

import "core:fmt"
import rl "vendor:raylib"

MUSIC_TIME_MARGIN_X :: 30
MUSIC_PROGRESS_MARGIN_X :: 90
MUSIC_PROGRESS_MARGIN_Y :: 25
MUSIC_PROGRESS_HEIGHT :: 15

main :: proc() {
    rl.SetConfigFlags({ .WINDOW_RESIZABLE, .MSAA_4X_HINT })

    rl.InitWindow(800, 600, "Last Dream Keeper")
    rl.SetWindowMinSize(800, 550)
    defer rl.CloseWindow()

    engine := CreateMusicEngine()
    defer CloseMusicEngine(engine)
    
    playlist := CreatePlaylist(engine)
    defer ClosePlaylist(&playlist)

    // Did not unload thumbnail pictures, download from somewhere and place into resources folder
    // Choosing same name for audio and image.
    PlaylistLoadMusic(
        &playlist,
        "resources/coldplay-hymn-for-the-weekend-fixed.mp3",
        "resources/coldplay-hymn-for-the-weekend-fixed.png",
        "Coldplay",
        "Hymn for the Weekend",
    )
    PlaylistLoadMusic(
        &playlist,
        "resources/unravel-from-the-first-take.flac",
        "resources/unravel-from-the-first-take.png",
        "Ling tosite sigure",
        "Unravel",
    )

    music := PlaylistCurrentMusic(playlist)
    LoadMusicTexture(music)

    PlayMusic(music)

    rl.SetTargetFPS(60)

    isSkipping := false

    timeDisplayWidth: f32 = 0.0
    timeDisplayDurStr: cstring = ""

    for !rl.WindowShouldClose() {
        delta := rl.GetFrameTime()

        w := rl.GetScreenWidth()
        h := rl.GetScreenHeight()
        
        mouse := rl.GetMousePosition()

        musicDuration: f32 = 0.0
        musicSeconds: f32 = 0.0
        musicProgress: f32 = 0.0
        isMusicPlaying: bool = false

        progressRectangle := rl.Rectangle{
            f32(MUSIC_PROGRESS_MARGIN_X), f32((h - MUSIC_PROGRESS_HEIGHT) - MUSIC_PROGRESS_MARGIN_Y),
            f32(w - MUSIC_PROGRESS_MARGIN_X * 2), MUSIC_PROGRESS_HEIGHT,
        }

        if music != nil {
            musicDuration = music.duration
            musicSeconds = GetMusicTime(music)
            musicProgress = musicSeconds / musicDuration * 100
            isMusicPlaying = IsMusicPlaying(music)

            if rl.IsKeyPressed(.SPACE) {
                if isMusicPlaying {
                    PauseMusic(music)
                } else {
                    PlayMusic(music)
                }
            }

            if rl.IsKeyPressed(.LEFT) {
                PauseMusic(music)

                nextSeconds := musicSeconds - 5.0
                if nextSeconds > 0.0 {
                    SetMusicTime(music, engine, nextSeconds)
                } else {
                    SetMusicTime(music, engine, 0)
                }

                PlayMusic(music)
            }

            if rl.IsKeyPressed(.RIGHT) {
                PauseMusic(music)

                nextSeconds := musicSeconds + 5.0
                if nextSeconds < musicDuration {
                    SetMusicTime(music, engine, nextSeconds)
                } else {
                    SetMusicTime(music, engine, musicDuration)
                }

                PlayMusic(music)
            }

            if rl.IsMouseButtonPressed(.LEFT) && rl.CheckCollisionPointRec(mouse, progressRectangle) {
                progress := (f32(mouse.x - MUSIC_PROGRESS_MARGIN_X) / f32(w - MUSIC_PROGRESS_MARGIN_X * 2)) * 100
                seconds := (musicDuration * progress) / 100

                if seconds > 0 && seconds < musicDuration {
                    SetMusicTime(music, engine, seconds)
                }
            }
        }

        if musicProgress >= 99.9 {
            PlaylistSwitchNext(&playlist)
            music = PlaylistCurrentMusic(playlist)

            timeDisplayWidth = 0.0

            PlayMusic(music)
        }

        progressBarRectangle := rl.Rectangle{
            progressRectangle.x, progressRectangle.y,
            (progressRectangle.width / 100.0) * musicProgress, MUSIC_PROGRESS_HEIGHT,
        }

        rl.BeginDrawing()
        rl.ClearBackground(rl.GRAY)

        rl.DrawText(
            rl.TextFormat("Played: %.1f%%", musicProgress),
            20, 20, 20,
            rl.WHITE,
        )

        rl.DrawTextEx(
            rl.GetFontDefault(),
            rl.TextFormat("%02d:%02d", i32(musicSeconds / 60), i32(musicSeconds) % 60),
            {MUSIC_TIME_MARGIN_X, f32(h - MUSIC_PROGRESS_MARGIN_Y * 2) + 8.0},
            16.0,
            1.0,
            rl.WHITE,
        )

        if timeDisplayWidth == 0.0 {
            timeDisplayDurStr = rl.TextFormat("%02d:%02d", i32(musicDuration / 60), i32(musicDuration) % 60)
            size := rl.MeasureTextEx(
                rl.GetFontDefault(),
                timeDisplayDurStr,
                16.0,
                1.0,
            )

            timeDisplayWidth := size.x
        }

        rl.DrawTextEx(
            rl.GetFontDefault(),
            rl.TextFormat("%02d:%02d", i32(musicDuration / 60), i32(musicDuration) % 60),
            {f32(w - MUSIC_TIME_MARGIN_X * 2) - timeDisplayWidth, f32(h - MUSIC_PROGRESS_MARGIN_Y * 2) + 8.0},
            16.0,
            1.0,
            rl.WHITE,
        )
        
        rl.DrawTextEx(
            rl.GetFontDefault(),
            rl.TextFormat("%s - %s", music.title, music.author),
            {f32(MUSIC_TIME_MARGIN_X), f32(h - 30 - MUSIC_PROGRESS_MARGIN_Y * 2)},
            26.0,
            1.0,
            rl.WHITE,
        )

        rl.DrawTexture(music.thumbnail_texture, i32(MUSIC_TIME_MARGIN_X), i32(h - MUSIC_IMAGE_SIZE - 42 - MUSIC_PROGRESS_MARGIN_Y * 2), rl.WHITE)

        rl.DrawRectangleRec(progressRectangle, rl.BLACK)
        rl.DrawRectangleRec(progressBarRectangle, rl.GREEN)

        rl.EndDrawing()
    }
}

