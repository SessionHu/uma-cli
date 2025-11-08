#!/bin/bash

BASE_URL='https://api.unminable.com/v5'

# addr = argv1
addr=$1
# coin = argv2
coin=$2

# print basic stat
printf '%s @ %s\n' "${coin}" "${addr}"

# addr coin stat
stat=`curl -sG "${BASE_URL}/address/${addr}?coin=${coin}"`

# print addr coin stat
printf 'Address Coin Stat: '
uuid=`jq -r .data.uuid <<< "${stat}"`
jq '{
  "uuid": .data.uuid,
  "balance": .data.balance,
  "network": .data.network
} + (
  .data.mining_key as $mining_key |
  .data.referral_code as $referral_code |
  { "mining_server_username": "\($mining_key).workername#\($referral_code)" }
)' <<< "${stat}"

# workers
printf 'Account Workers: '
workers=`curl -sG "${BASE_URL}/account/${uuid}/workers"`
jq '
.data |
  with_entries(
    .value = (
      if .value.workers | length > 0 then
        .value.workers | map({
          online: .online,
          name: .name,
          last_ts: .last,
          reported_hashrate: .rhr,
          calced_hashrate: .chr
        })
      else
        empty
      end
    )
  )
|
map_values(
  if . != null then . else empty end
)
' <<< "${workers}"
