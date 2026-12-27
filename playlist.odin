package main

import rl "vendor:raylib"

Playlist :: struct {
    engine: ^MusicEngine,
    musics: [dynamic]^Music,
    current_track: u32,
}

CreatePlaylist :: proc(engine: ^MusicEngine) -> Playlist {
    return {
        engine = engine,
        musics = make([dynamic]^Music),
        current_track = 0,
    }
}

PlaylistLoadMusic :: proc(playlist: ^Playlist, filepath: string, thumbnail: string, author: string, title: string) {
    append(&playlist.musics, OpenMusic(playlist.engine, filepath, thumbnail, author, title))
}

PlaylistCurrentMusic :: proc(playlist: Playlist) -> ^Music {
    if len(playlist.musics) == 0 {
        return nil
    }

    return playlist.musics[playlist.current_track]
}

PlaylistSwitchNext :: proc(playlist: ^Playlist) {
    if len(playlist.musics) == 0 {
        return
    }

    old_track := playlist.current_track
    nextTrackIndex := playlist.current_track + 1

    if int(nextTrackIndex) >= len(playlist.musics) {
        playlist.current_track = 0
    } else {
        playlist.current_track = nextTrackIndex
    }

    if old_track != playlist.current_track {
        ClearMusicTexture(playlist.musics[old_track])
        LoadMusicTexture(playlist.musics[playlist.current_track])
    }
}

ClosePlaylist :: proc(playlist: ^Playlist) {
    for music in playlist.musics {
        CloseMusic(music)
    }

    delete(playlist.musics)
    playlist.current_track = 0
}

