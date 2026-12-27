package main

import "core:strings"
import ma "vendor:miniaudio"
import rl "vendor:raylib"

import "core:fmt"
import "core:os"

DELAY_IN_SECONDS :: 0.2
DECAY             :: 0.25
MUSIC_IMAGE_SIZE :: 260

Music :: struct {
    filepath: cstring,
    sound:    ma.sound,
    duration: f32,

    thumbnail: rl.Image,
    thumbnail_texture: rl.Texture,
    author: cstring,
    title: cstring,
}

MusicEngine :: struct {
    engine:             ma.engine,
    delay_node:         ma.delay_node,
    delay_node_config:  ma.delay_node_config,
}

CreateMusicEngine :: proc() -> ^MusicEngine {
    music_engine, err := new(MusicEngine)
    if err != nil {
        fmt.eprintln("Could not allocate MusicEngine.")
        os.exit(-1)
    }

    if ma.engine_init(nil, &music_engine.engine) != .SUCCESS {
        fmt.eprintln("Failed to initialize audio engine.")
        free(music_engine)
        os.exit(-2)
    }

    channels := ma.engine_get_channels(&music_engine.engine)
    sample_rate := ma.engine_get_sample_rate(&music_engine.engine)
    delay_in_frames := u32(f32(sample_rate) * DELAY_IN_SECONDS)

    music_engine.delay_node_config = ma.delay_node_config_init(
        channels,
        sample_rate,
        delay_in_frames,
        DECAY,
    )

    node_graph := ma.engine_get_node_graph(&music_engine.engine)

    if ma.delay_node_init(
        node_graph,
        &music_engine.delay_node_config,
        nil,
        &music_engine.delay_node,
    ) != .SUCCESS {
        fmt.eprintln("Failed to initialize delay node.")
        ma.engine_uninit(&music_engine.engine)
        free(music_engine)
        os.exit(-3)
    }

    if ma.node_attach_output_bus(
        cast(^ma.node)&music_engine.delay_node,
        0,
        ma.engine_get_endpoint(&music_engine.engine),
        0,
    ) != .SUCCESS {
        fmt.eprintln("Failed to attach delay node to output bus.")
        ma.delay_node_uninit(&music_engine.delay_node, nil)
        ma.engine_uninit(&music_engine.engine)
        free(music_engine)
        os.exit(-4)
    }

    return music_engine
}

OpenMusic :: proc(
    engine: ^MusicEngine,
    filepath: string,
    thumbnail: string,
    author: string,
    title: string,
) -> ^Music {
    music, err := new(Music)
    if err != nil {
        fmt.eprintln("Could not allocate Music.")
        os.exit(-5)
    }

    thumbnail_path := strings.clone_to_cstring(thumbnail)
    defer delete(thumbnail_path)

    music.thumbnail = rl.LoadImage(thumbnail_path)

    if music.thumbnail.data != nil {
        rl.ImageResize(&music.thumbnail, MUSIC_IMAGE_SIZE, MUSIC_IMAGE_SIZE);
    }

    music.filepath = strings.clone_to_cstring(filepath)
    music.author = strings.clone_to_cstring(author)
    music.title = strings.clone_to_cstring(title)

    if ma.sound_init_from_file(
        &engine.engine,
        music.filepath,
        {},
        nil,
        nil,
        &music.sound,
    ) != .SUCCESS {
        fmt.eprintln("Failed to initialize sound.")
        free(music)
        os.exit(-6)
    }

    if ma.node_attach_output_bus(
        cast(^ma.node)&music.sound,
        0,
        cast(^ma.node)&engine.delay_node,
        0,
    ) != .SUCCESS {
        fmt.eprintln("Failed to attach sound node to delay node.")
        ma.sound_uninit(&music.sound)
        free(music)
        os.exit(-7)
    }

    result := ma.sound_get_length_in_seconds(&music.sound, &music.duration)

    if result != .SUCCESS {
        music.duration = 0.0
    }

    return music
}

PlayMusic :: proc(music: ^Music) {
    if ma.sound_start(&music.sound) != .SUCCESS {
        fmt.eprintln("Failed to start sound.")
        os.exit(-8)
    }
}

PauseMusic :: proc(music: ^Music) {
    if ma.sound_stop(&music.sound) != .SUCCESS {
        fmt.eprintln("Failed to pause music.")
    }
}

GetMusicTime :: proc(music: ^Music) -> f32 {
    seconds: f32
    result := ma.sound_get_cursor_in_seconds(&music.sound, &seconds)

    if result != .SUCCESS {
        return 0
    }

    return seconds
}

IsMusicPlaying :: proc(music: ^Music) -> bool {
    return true if ma.sound_is_playing(&music.sound) else false
}

SetMusicTime :: proc(
    music: ^Music,
    engine: ^MusicEngine,
    seconds: f32,
) {
    sample_rate := ma.engine_get_sample_rate(&engine.engine)
    frame := u64(seconds * f32(sample_rate))

    if ma.sound_seek_to_pcm_frame(&music.sound, frame) != .SUCCESS {
        fmt.eprintln("Failed to seek music.")
    }
}

LoadMusicTexture :: proc(music: ^Music) {
    music.thumbnail_texture = rl.LoadTextureFromImage(music.thumbnail)
}

ClearMusicTexture :: proc(music: ^Music) {
    rl.UnloadTexture(music.thumbnail_texture)
}

CloseMusic :: proc(music: ^Music) {
    if music == nil {
        return
    }

    ma.sound_uninit(&music.sound)
    delete(music.filepath)

    rl.UnloadImage(music.thumbnail)
    rl.UnloadTexture(music.thumbnail_texture)

    delete(music.author)
    delete(music.title)
    
    free(music)
}

CloseMusicEngine :: proc(engine: ^MusicEngine) {
    if engine == nil {
        return
    }

    ma.delay_node_uninit(&engine.delay_node, nil)
    ma.engine_uninit(&engine.engine)
    free(engine)
}

