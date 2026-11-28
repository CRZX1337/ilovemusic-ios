//
//  StationCatalog.swift
//  ilovemusic-ios
//

import Foundation

/// The stations of ilovemusic.de.
///
/// All mounts and stream paths were verified against the broadcaster's own channel
/// list (`ilovemusic.de/typo3conf/ext/ep_channel/Scripts/listChannels.php`) and the
/// public "Stream-Adressen" page. Every stream is plain HTTPS MP3 at 192 kbit/s.
enum StationCatalog {

    static let featured: Station = all[0]

    static let all: [Station] = [
        Station(id: "ilm_iloveradio",
                name: "I♥RADIO",
                subtitle: "Die besten Hits",
                genre: .charts,
                symbol: "dot.radiowaves.left.and.right",
                palette: .magenta),

        Station(id: "ilm_ilove2dance",
                name: "I♥2 DANCE",
                subtitle: "Dance & EDM",
                genre: .dance,
                symbol: "bolt.fill",
                palette: .midnight),

        Station(id: "ilm_ilovehiphop",
                name: "I♥HIP HOP",
                subtitle: "Rap & Hip Hop",
                genre: .hiphop,
                symbol: "music.mic",
                palette: .midnight),

        Station(id: "ilm_ilovemashup",
                name: "I♥MASHUP",
                subtitle: "Mashups nonstop",
                genre: .party,
                symbol: "sparkles",
                palette: .candy),

        Station(id: "ilm_ilovedeutschrapbeste",
                name: "I♥DEUTSCHRAP BESTE",
                subtitle: "Deutschrap Hits",
                genre: .rap,
                symbol: "microphone.fill",
                palette: .ember),

        Station(id: "ilm_ilovethebeach",
                name: "I♥THE BEACH",
                subtitle: "Sommer-Vibes",
                genre: .chill,
                symbol: "sun.max.fill",
                palette: .sunset),

        Station(id: "ilm_ilovetop100charts",
                name: "I♥TOP 100 CHARTS",
                subtitle: "Die Top 100",
                genre: .charts,
                symbol: "chart.line.uptrend.xyaxis",
                palette: .aurora),

        Station(id: "ilm_ilovemusicandchill",
                name: "I♥MUSIC & CHILL",
                subtitle: "Entspannen",
                genre: .chill,
                symbol: "moon.stars.fill",
                palette: .ocean),

        Station(id: "ilm_ilovehitshistory",
                name: "I♥HITS HISTORY",
                subtitle: "Hits von damals",
                genre: .retro,
                symbol: "clock.arrow.circlepath",
                palette: .gold),

        Station(id: "ilm_ilovenewpop",
                name: "I♥BIGGEST POP HITS",
                subtitle: "Pop nonstop",
                genre: .charts,
                symbol: "star.fill",
                palette: .candy),

        Station(id: "ilm_iloveusonlyrapradio",
                name: "I♥US ONLY RAP",
                subtitle: "US Rap",
                genre: .rap,
                symbol: "music.note.list",
                palette: .midnight),

        Station(id: "ilm_ilovepartyhard",
                name: "I♥PARTY HARD",
                subtitle: "Party nonstop",
                genre: .party,
                symbol: "party.popper.fill",
                palette: .ember),

        Station(id: "ilm_ilovethesun",
                name: "I♥THE SUN",
                subtitle: "Sonne & Sommer",
                genre: .chill,
                symbol: "sun.max.fill",
                palette: .gold),

        Station(id: "ilm_ilovechillhop",
                name: "I♥CHILLHOP",
                subtitle: "Chillhop & Beats",
                genre: .chill,
                symbol: "leaf.fill",
                palette: .mint),

        Station(id: "ilm_ilovegreatesthits",
                name: "I♥GREATEST HITS",
                subtitle: "Greatest Hits",
                genre: .retro,
                symbol: "crown.fill",
                palette: .magenta),

        Station(id: "ilm_ilovesugarradio",
                name: "I♥SUGAR RADIO",
                subtitle: "Süße Hits",
                genre: .charts,
                symbol: "heart.fill",
                palette: .candy),

        Station(id: "ilm_ilovemalle",
                name: "I♥MALLE",
                subtitle: "Malle-Party",
                genre: .party,
                symbol: "ticket.fill",
                palette: .sunset),

        Station(id: "ilm_ilovedancehistory",
                name: "I♥DANCE HISTORY",
                subtitle: "Dance von damals",
                genre: .retro,
                symbol: "waveform",
                palette: .aurora),

        Station(id: "ilm_ilovehiphophistory",
                name: "I♥HIP HOP HISTORY",
                subtitle: "Hip Hop History",
                genre: .retro,
                symbol: "music.note.list",
                palette: .ocean),

        Station(id: "ilm_ilovetrashpop",
                name: "I♥TRASHPOP",
                subtitle: "Trashpop",
                genre: .party,
                symbol: "sparkles",
                palette: .lime),

        Station(id: "ilm-ihit-quiz",
                name: "I♥HIT-QUIZ",
                subtitle: "Rate die Hits",
                genre: .charts,
                symbol: "questionmark.circle.fill",
                palette: .lime),

        Station(id: "ilm_ilovehardstyle",
                name: "I♥HARDSTYLE",
                subtitle: "Hardstyle",
                genre: .dance,
                symbol: "bolt.fill",
                palette: .ember),

        Station(id: "ilm_ilovemainstagemadness",
                name: "I♥MAINSTAGE",
                subtitle: "Festival-Sound",
                genre: .party,
                symbol: "sparkles",
                palette: .magenta),

        Station(id: "ilm_iloveworkout",
                name: "I♥WORKOUT",
                subtitle: "Workout-Power",
                genre: .dance,
                symbol: "dumbbell.fill",
                palette: .lime),

        Station(id: "ilm_ilovethe90s",
                name: "I♥THE 90S",
                subtitle: "Die 90er",
                genre: .retro,
                symbol: "clock.arrow.circlepath",
                palette: .sunset),

        Station(id: "ilm_hiphop-2023-jahrescharts",
                name: "I♥HIP HOP 2026",
                subtitle: "Hip Hop Charts",
                genre: .hiphop,
                symbol: "chart.line.uptrend.xyaxis",
                palette: .midnight),

        Station(id: "ilm_dance-2023-jahrescharts",
                name: "I♥DANCE 2026",
                subtitle: "Dance Charts",
                genre: .dance,
                symbol: "chart.line.uptrend.xyaxis",
                palette: .ocean),

        Station(id: "ilm_ilove2000throwbacks",
                name: "I♥2000+ THROWBACKS",
                subtitle: "Throwbacks 2000+",
                genre: .retro,
                symbol: "clock.arrow.circlepath",
                palette: .candy),

        Station(id: "ilm_ilove2010throwbacks",
                name: "I♥2010+ THROWBACKS",
                subtitle: "Throwbacks 2010+",
                genre: .retro,
                symbol: "clock.arrow.circlepath",
                palette: .aurora),

        Station(id: "ilm_ilovebass",
                name: "I♥BASS BY HBZ",
                subtitle: "Bass by HBZ",
                genre: .dance,
                symbol: "waveform",
                palette: .midnight),

        Station(id: "ilm_iloveradiorock",
                name: "I♥ROCK RADIO",
                subtitle: "Rock nonstop",
                genre: .rock,
                symbol: "guitars.fill",
                palette: .ember),

        Station(id: "ilm-ichillout_beats",
                name: "I♥CHILLOUT BEATS",
                subtitle: "Chillout",
                genre: .chill,
                symbol: "moon.stars.fill",
                palette: .mint),

        Station(id: "ilm_ilovedeutschrapfirst",
                name: "I♥DEUTSCHRAP FIRST",
                subtitle: "Deutschrap First",
                genre: .rap,
                symbol: "microphone.fill",
                palette: .sunset),

        Station(id: "ilm_hits-2023-jahrescharts",
                name: "I♥HITS 2026",
                subtitle: "Hits des Jahres",
                genre: .charts,
                symbol: "chart.line.uptrend.xyaxis",
                palette: .magenta),

        Station(id: "ilm-ilovekpop",
                name: "I♥K-POP",
                subtitle: "K-Pop",
                genre: .charts,
                symbol: "star.fill",
                palette: .candy),

        Station(id: "ilm-buffelradio",
                name: "I♥BÜFFELRADIO",
                subtitle: "Büffel-Party",
                genre: .party,
                symbol: "party.popper.fill",
                palette: .lime),

        Station(id: "ilm-itomorrowland_one_world_radio_germany",
                name: "I♥TOMORROWLAND",
                subtitle: "Tomorrowland",
                genre: .dance,
                symbol: "sparkles",
                palette: .aurora),

        Station(id: "ilm_ilovexmas",
                name: "I♥X-MAS",
                subtitle: "Weihnachten",
                genre: .party,
                symbol: "snowflake",
                palette: .ocean),

        Station(id: "ilm-ilovethesummer",
                name: "I♥THE SUMMER",
                subtitle: "Summer Hits",
                genre: .chill,
                symbol: "sun.max.fill",
                palette: .gold)
    ]

    static func stations(in genre: Genre) -> [Station] {
        all.filter { $0.genre == genre }
    }
}
