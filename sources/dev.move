module devhub::dev {
    use std::option::{Self,Option};
    use std::string::{Self,String};
    use sui::tx_context::{Self,TxContext};
    use sui::transfer;
    use sui::object::{Self,UID,ID};
    use sui::url::{Self,url},
    use sui::coin{Self,Coin};
    use sui::sui::SUI;
    use sui::object_table::{Self,ObjectTable};
    use sui::event;

    const NOT_THE_OWNER: u64 = 0;
    const MIN_COST: u64 = 1;
    const INNSUFFICENT_FUND: u64 =1;
    
    public struct DEV has key, store {
        id: UID ,
        name: String,
        owner: address,
        title: String,
        img_url: url,
        description: option<String>,
        years_of_exp: u8,
        technologies: String,
        profile: String,
        contact: String,
    struct DEV has key {
        id: UID,
        owner: address,
        counter:  u64,
        cards: ObjectTable<u64 ,DEV>
           }    
    struct DEVCARD has key {
        id: ID
        name: String,

    }

    }
}