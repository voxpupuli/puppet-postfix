(*
Module: Test_Postfix_Transport_Port
  Provides unit tests and examples for the <Postfix_Transport_Port> lens.
*)

module Test_Postfix_Transport_Port =

(* View: conf *)
let conf = "# a comment
the.backed-up.domain.tld       relay:[their.mail.host.tld]
.my.domain   :
*            smtp:outbound-relay.my.domain
example.com      :[gateway.example.com]
user.foo@example.com
    smtp:bar.example:2025
gmail.com smtp:[smtp.google.com]:25
example.org :[relay.example.org]:587
example.net smtp:[ipv6:2001:db8::1]:25
.example.com     error:mail for *.example.com is not deliverable
"

(* Test: Postfix_Transport_Port.lns *)
test Postfix_Transport_Port.lns get conf =
  { "#comment" = "a comment" }
  { "pattern" = "the.backed-up.domain.tld"
    { "transport" = "relay" }
    { "nexthop" = "[their.mail.host.tld]" } }
  { "pattern" = ".my.domain"
    { "transport" }
    { "nexthop" } }
  { "pattern" = "*"
    { "transport" = "smtp" }
    { "nexthop" = "outbound-relay.my.domain" } }
  { "pattern" = "example.com"
    { "transport" }
    { "nexthop" = "[gateway.example.com]" } }
  { "pattern" = "user.foo@example.com"
    { "transport" = "smtp" }
    { "nexthop" = "bar.example:2025" } }
  { "pattern" = "gmail.com"
    { "transport" = "smtp" }
    { "nexthop" = "[smtp.google.com]:25" } }
  { "pattern" = "example.org"
    { "transport" }
    { "nexthop" = "[relay.example.org]:587" } }
  { "pattern" = "example.net"
    { "transport" = "smtp" }
    { "nexthop" = "[ipv6:2001:db8::1]:25" } }
  { "pattern" = ".example.com"
    { "transport" = "error" }
    { "nexthop" = "mail for *.example.com is not deliverable" } }

(* Test: Postfix_Transport_Port.lns
     Entries written by older versions of this module still parse *)
test Postfix_Transport_Port.lns get "user@example.com [12.34.56.78]:587\n" =
  { "pattern" = "user@example.com"
    { "host" = "[12.34.56.78]" }
    { "port" = "587" } }

(* Test: Postfix_Transport_Port.lns
     Converting an old host/port entry *)
test Postfix_Transport_Port.lns put "gmail.com [smtp.google.com]:25\n" after
  rm "/pattern/host";
  rm "/pattern/port";
  set "/pattern/transport" "smtp";
  set "/pattern/nexthop" "[smtp.google.com]:25"
  = "gmail.com smtp:[smtp.google.com]:25\n"
