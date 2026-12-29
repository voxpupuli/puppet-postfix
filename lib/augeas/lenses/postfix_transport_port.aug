(*
Module: Postfix_Transport_Port
  Parses /etc/postfix/transport, allowing a port after a bracketed nexthop

Author: based on the upstream Postfix_Transport lens by Raphael Pinson

About: Reference
  This lens is a copy of the upstream Postfix_Transport lens whose
  nexthop also accepts "[host]:port", as in "smtp:[relay.example.com]:587",
  and bracketed IPv6 addresses, as in "smtp:[ipv6:2001:db8::1]:25".
  It has no autoload filter so it does not clash with the upstream lens.
  Remove it once the minimum supported agent ships hercules-team/augeas#935.

About: License
   This file is licenced under the LGPL v2+, like the rest of Augeas.

About: Examples
   The <Test_Postfix_Transport_Port> file contains various examples and tests.
*)

module Postfix_Transport_Port =

(* View: space_or_eol *)
let space_or_eol = del /([ \t]*\n)?[ \t]+/ " "

(* View: colon *)
let colon = Sep.colon

(* View: nexthop *)
let nexthop =
     let host_re = "[" . /[A-Za-z0-9_.:-]+/ . "]" . (":" . Rx.integer)?
                 | /[A-Za-z]([^\n]*[^ \t\n])?/
  in [ label "nexthop" . (store host_re)? ]

(* View: transport *)
let transport = [ label "transport" . (store Rx.word)? ]
                . colon . nexthop

(* View: nexthop_smtp *)
let nexthop_smtp =
     let host_re = "[" . Rx.word . "]" | Rx.word
  in [ label "host" . store host_re ]
     . colon
     . [ label "port" . store Rx.integer ]

(* View: record *)
let record = [ label "pattern" . store /[A-Za-z0-9@\*._-]+/
             . space_or_eol . (transport | nexthop_smtp)
             . Util.eol ]

(* View: lns *)
let lns = (Util.empty | Util.comment | record)*
