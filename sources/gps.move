module 0x0::gps {

    use sui::object::{UID};
    use sui::object;                          
    use sui::tx_context::{TxContext, epoch_timestamp_ms};
    use sui::transfer;

    const TARGET_LAT: u64 = 34701909;
    const TARGET_LNG: u64 = 135494977;
    const ALLOWED_DIST: u64 = 200;

    public struct StayRecord has key {
        id: UID,
        user: address,
        total_minutes: u64,
        last_update: u64,
    }

    public entry fun init_user(ctx: &mut TxContext) {
        let record = StayRecord {
            id: object::new(ctx),
            user: ctx.sender(),
            total_minutes: 0,
            last_update: epoch_timestamp_ms(ctx),
        };
        transfer::share_object(record);
    }

    public entry fun submit_gps(
        record: &mut StayRecord,
        lat: u64,
        lng: u64,
        timestamp: u64,
        _ctx: &mut TxContext
    ) {
        assert!(is_inside(lat, lng), 100);
        let diff = timestamp - record.last_update;
        let minutes = diff / 60000;
        record.total_minutes = record.total_minutes + minutes;
        record.last_update = timestamp;
    }

    public fun get_minutes(record: &StayRecord): u64 {
        record.total_minutes
    }

    fun is_inside(lat: u64, lng: u64): bool {
        let d_lat = if (TARGET_LAT > lat) TARGET_LAT - lat else lat - TARGET_LAT;
        let d_lng = if (TARGET_LNG > lng) TARGET_LNG - lng else lng - TARGET_LNG;
        d_lat + d_lng < ALLOWED_DIST
    }
}