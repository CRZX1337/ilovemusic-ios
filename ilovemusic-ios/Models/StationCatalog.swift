//
//  StationCatalog.swift
//  ilovemusic-ios
//

import Foundation

/// The official channels of ilovemusic.de.
///
/// Names, descriptions and channel colours are taken from the broadcaster's own
/// channel list (`ilovemusic.de/typo3conf/ext/ep_channel/Scripts/listChannels.php`)
/// and the inline `background-color` of every channel element on the website.
/// `channelID` is the broadcaster's channel number, which the live playlist endpoint
/// uses to report the current track. Streams run through
/// `https://play.ilovemusic.de/<mount>/mp3-192/`, which redirects to a signed
/// `radiohost.de` edge server. All of them are HTTPS MP3 at 192 kbit/s.
enum StationCatalog {

    static let featured: Station = all[0]

    static let all: [Station] = [
        Station(id: "ilm_iloveradio",
                channelID: "1",
                name: "I LOVE RADIO",
                tagline: "Das Beste aus allen I Love Music Channels: Charts, Dance, Hip Hop & Throwbacks",
                genre: .charts,
                hexColor: "#FFFFFF"),

        Station(id: "ilm_ilove2dance",
                channelID: "2",
                name: "I♥2 DANCE",
                tagline: "Club-Hits, Dance Classics & exklusive DJ-Sets",
                genre: .dance,
                hexColor: "#00D5FF"),

        Station(id: "ilm_ilove2000throwbacks",
                channelID: "37",
                name: "I♥2000+ THROWBACKS",
                tagline: "Throwbacks 4ever! 2000er Nummer-1-Hits & Lieblingslieder reloaded",
                genre: .retro,
                hexColor: "#B34F4F"),

        Station(id: "ilm_ilove2010throwbacks",
                channelID: "38",
                name: "I♥2010+ THROWBACKS",
                tagline: "Throwbacks 4ever! 2010er Nummer-1-Hits und deine Favorites der 2010er",
                genre: .retro,
                hexColor: "#DB377E"),

        Station(id: "ilm_ilovebass",
                channelID: "39",
                name: "I♥BASS BY HBZ",
                tagline: "Der offizielle Radiosender von HBz. Hypertechno, Bass & Bounce 24/7 – hosted by HBz",
                genre: .dance,
                hexColor: "#1F1F1F"),

        Station(id: "ilm_ilovenewpop",
                channelID: "16",
                name: "I♥BIGGEST POP HITS",
                tagline: "Justin, Taylor, Harry, Olivia, Billie & Friends",
                genre: .charts,
                hexColor: "#DB377E"),

        Station(id: "ilm-buffelradio",
                channelID: "225",
                name: "I♥BÜFFELRADIO",
                tagline: "Hier kommt der Büffelmann: Der Partysender von Lorenz Büffel – Baila Baila Baila Baila!",
                genre: .party,
                hexColor: "#DF2F1D"),

        Station(id: "ilm_ilovechillhop",
                channelID: "20",
                name: "I♥CHILLHOP",
                tagline: "Lofi Hip Hop & Chill Beats. Your source for the Chillest in Hiphop, Jazzhop and Triphop",
                genre: .chill,
                hexColor: "#714B85"),

        Station(id: "ilm-ichillout_beats",
                channelID: "102",
                name: "I♥CHILLOUT BEATS",
                tagline: "Lounge & Chill Beats by ilovemusic.de",
                genre: .chill,
                hexColor: "#714B85"),

        Station(id: "ilm_dance-2023-jahrescharts",
                channelID: "36",
                name: "I♥DANCE 2026",
                tagline: "Deutschlands erfolgreichste Hits des Jahres von GfK Entertainment für I Love Music",
                genre: .dance,
                hexColor: "#FF0000"),

        Station(id: "ilm_ilovedancehistory",
                channelID: "26",
                name: "I♥DANCE HISTORY",
                tagline: "Dance Music History in the making: Legendäre Dancefloor Anthems und Alltime-Classics",
                genre: .retro,
                hexColor: "#00AAFF"),

        Station(id: "ilm_ilovedeutschrapbeste",
                channelID: "6",
                name: "I♥DEUTSCHRAP BESTE",
                tagline: "Dreist! Einfach nur Deutschrap und 1 nice Party. Beste Playlist für deutschen Rap und Hiphop",
                genre: .rap,
                hexColor: "#6F9E00"),

        Station(id: "ilm_ilovedeutschrapfirst",
                channelID: "104",
                name: "I♥DEUTSCHRAP FIRST!",
                tagline: "Neuer Deutscher Rap und Hip Hop. Die besten und wichtigsten neuen Deutschrap-Songs",
                genre: .rap,
                hexColor: "#6F9E00"),

        Station(id: "ilm_ilovegreatesthits",
                channelID: "21",
                name: "I♥GREATEST HITS",
                tagline: "The world's greatest! Nummer-1-Hits und die größten Pop-Hits der 2000er",
                genre: .retro,
                hexColor: "#D0D691"),

        Station(id: "ilm_ilovehardstyle",
                channelID: "31",
                name: "I♥HARDSTYLE",
                tagline: "Alle Harder Styles: Hardstyle, Tekk, Hard Dance & Trancy Bouncy Techno all day all night",
                genre: .dance,
                hexColor: "#2D2D38"),

        Station(id: "ilm_ilovehiphop",
                channelID: "4",
                name: "I♥HIP HOP",
                tagline: "Deutschrap x US-Rap x Throwbacks. Word!",
                genre: .hiphop,
                hexColor: "#4A5746"),

        Station(id: "ilm_hiphop-2023-jahrescharts",
                channelID: "35",
                name: "I♥HIP HOP 2026",
                tagline: "Deutschlands erfolgreichste Hits des Jahres von GfK Entertainment für I Love Music",
                genre: .hiphop,
                hexColor: "#FF0000"),

        Station(id: "ilm_ilovehiphophistory",
                channelID: "27",
                name: "I♥HIP HOP HISTORY",
                tagline: "Oldschool Rap & Hip Hop Throwbacks",
                genre: .retro,
                hexColor: "#D1B200"),

        Station(id: "ilm-ihit-quiz",
                channelID: "30",
                name: "I♥HIT-QUIZ",
                tagline: "Bist du Hitster oder bist du Flopster? Let's Quiz!",
                genre: .charts,
                hexColor: "#E48100"),

        Station(id: "ilm_hits-2023-jahrescharts",
                channelID: "109",
                name: "I♥HITS 2026",
                tagline: "Deutschlands erfolgreichste Hits des Jahres von GfK Entertainment für I Love Music",
                genre: .charts,
                hexColor: "#FF0000"),

        Station(id: "ilm_ilovehitshistory",
                channelID: "15",
                name: "I♥HITS HISTORY",
                tagline: "Throwbacks 4ever! 90er & 2000er, Partyclassics und Lieblingslieder reloaded",
                genre: .retro,
                hexColor: "#B34F4F"),

        Station(id: "ilm-ilovekpop",
                channelID: "122",
                name: "I♥K-POP",
                tagline: "BTS, BLACKPINK, KATSEYE, Stray Kids & Friends – 24/7 K-Pop Radio von ilovemusic.de",
                genre: .charts,
                hexColor: "#F393D6"),

        Station(id: "ilm_ilovemainstagemadness",
                channelID: "32",
                name: "I♥MAINSTAGE",
                tagline: "Hands up! Festival-Tunes & Bigroom Bangers",
                genre: .party,
                hexColor: "#85EDC0"),

        Station(id: "ilm_ilovemalle",
                channelID: "25",
                name: "I♥MALLE",
                tagline: "Malle-Hits 2026 – die Nonstop-Mallorca-Party",
                genre: .party,
                hexColor: "#B5587F"),

        Station(id: "ilm_ilovemashup",
                channelID: "5",
                name: "I♥MASHUP",
                tagline: "24/7 Mash-ups & exklusive Bootlegs – mash it up!",
                genre: .party,
                hexColor: "#9900FF"),

        Station(id: "ilm_ilovemusicandchill",
                channelID: "10",
                name: "I♥MUSIC&CHILL",
                tagline: "Slow down! Chilled out Pop und smoother Hip Hop. Gibt dir gute Vibes den ganzen Tag",
                genre: .chill,
                hexColor: "#D086D1"),

        Station(id: "ilm_ilovepartyhard",
                channelID: "18",
                name: "I♥PARTY HARD",
                tagline: "Partyhits und All-Time-Classics für Deutschlands größte Onlineparty",
                genre: .party,
                hexColor: "#FF00CC"),

        Station(id: "ilm_iloveradiorock",
                channelID: "41",
                name: "I♥ROCK RADIO",
                tagline: "Make some noise! Rock und alternative Sounds. This is the rock show!",
                genre: .rock,
                hexColor: "#ADADAD"),

        Station(id: "ilm_ilovesugarradio",
                channelID: "23",
                name: "I♥SUGAR RADIO",
                tagline: "Robin Schulz' very own 24/7 live radio station",
                genre: .charts,
                hexColor: "#00F291"),

        Station(id: "ilm_ilovethe90s",
                channelID: "34",
                name: "I♥THE 90S",
                tagline: "The 90s Station: 1990 bis 2000 never forget!",
                genre: .retro,
                hexColor: "#FF00CC"),

        Station(id: "ilm_ilovethebeach",
                channelID: "7",
                name: "I♥THE BEACH",
                tagline: "Welcome to the Beach! Chilled House, Afrohouse & Deephouse für Pool & Beach & Bar",
                genre: .chill,
                hexColor: "#FFC400"),

        Station(id: "ilm_ilovethesun",
                channelID: "19",
                name: "I♥THE SUN",
                tagline: "Afrobeats Radio, Latin, Reggaeton, Amapiano: alle Sommerhits 2026, Bad Bunny & Friends",
                genre: .chill,
                hexColor: "#EDD839"),

        Station(id: "ilm-ilovethesummer",
                channelID: nil,
                name: "I♥THE SUMMER",
                tagline: "Unser Summer x Sunshine Pop-up-Radio by ilovemusic.de",
                genre: .chill,
                hexColor: "#FF7A3C"),

        Station(id: "ilm-itomorrowland_one_world_radio_germany",
                channelID: "101",
                name: "I♥TOMORROWLAND",
                tagline: "One World Radio – The Sound of Tomorrowland",
                genre: .dance,
                hexColor: "#560F92"),

        Station(id: "ilm_ilovetop100charts",
                channelID: "9",
                name: "I♥TOP 100 CHARTS",
                tagline: "Top Hits Germany – hot, up and coming!",
                genre: .charts,
                hexColor: "#FF0000"),

        Station(id: "ilm_ilovetrashpop",
                channelID: "29",
                name: "I♥TRASHPOP",
                tagline: "Der XXXtreme Partychannel von I Love Music: Partyhits & Trashpop. Abfahrt!",
                genre: .party,
                hexColor: "#FF00CC"),

        Station(id: "ilm_iloveusonlyrapradio",
                channelID: "17",
                name: "I♥US ONLY RAP RADIO",
                tagline: "US-Rap, Trap & Hip Hop – der TurnUp ist real!",
                genre: .rap,
                hexColor: "#343857"),

        Station(id: "ilm_iloveworkout",
                channelID: "33",
                name: "I♥WORKOUT",
                tagline: "Work it out, now! Die gemixte Nonstop-DJ-Playlist mit tighten Beats für endlosen Energy-Boost!",
                genre: .dance,
                hexColor: "#ACEB00"),

        Station(id: "ilm_ilovexmas",
                channelID: "8",
                name: "I♥X-MAS",
                tagline: "Beste. Weihnachten. Ever.",
                genre: .party,
                hexColor: "#800000")
    ]

    static func stations(in genre: Genre) -> [Station] {
        all.filter { $0.genre == genre }
    }
}
