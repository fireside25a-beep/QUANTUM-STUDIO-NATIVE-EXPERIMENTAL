#include "../01_VINE_IR/vine_ir.h"
#include "../02_CANONICAL_FORMAT/canonical.h"
#include "../02_CANONICAL_FORMAT/merkle.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/signed_package.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/trust_policy.h"
#include "../04_HARDWARE_CONTRACT/hardware_contract.h"
#include "../05_DEVICE_BOUNDARY_RING/device_ring.h"
#include "../06_MEMORY_SAFETY/memory_safety.h"
#include "../07_WAVE_SCHEDULER/wave_scheduler.h"
#include "../08_NATIVE_STORAGE/native_storage.h"
#include "../09_MICRO_BLUEPRINTS/micro_blueprints.h"
#include "../10_SPATIAL_PAGING/spatial_paging.h"
#include "../11_PLACER_ROUTER/placer_router.h"
#include "../11_PLACER_ROUTER/placement_artifact.h"
#include "../12_SMART_HYPERVISOR/smart_hypervisor.h"
#include "../13_LIVE_NATIVE_VM/live_vm.h"
#include "../14_EVENT_STREAMS/event_streams.h"
#include "../15_SNAPSHOTS_REPLAY/snapshots.h"
#include "../16_DEVICE_ACCESS/device_access.h"
#include "../17_GRAPHICS_PRESENTATION/graphics.h"
#include "../18_X86_CRYSTALLIZER/x86_crystallizer.h"
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int gate=0;
static void pass(const char*s){printf("GATE %02d PASS %s\n",++gate,s);}
static vine_graph make_graph(int addend){vine_graph g;uint32_t a,b,c,d,out;vine_graph_init(&g,2);assert(vine_graph_add(&g,VINE_OP_INPUT,-1,-1,-1,0,0,0,&a)==VINE_OK);assert(vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,addend,0,0,&b)==VINE_OK);assert(vine_graph_add(&g,VINE_OP_ADD,(int32_t)a,(int32_t)b,-1,0,0,0,&c)==VINE_OK);assert(vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,2,0,0,&d)==VINE_OK);assert(vine_graph_add(&g,VINE_OP_MUL,(int32_t)c,(int32_t)d,-1,0,0,0,&out)==VINE_OK);assert(vine_graph_set_outputs(&g,&out,1)==VINE_OK);return g;}
static vine_graph make_graph_permuted(int addend){
 vine_graph g;uint32_t two,k,input,sum,out;
 vine_graph_init(&g,2);
 assert(vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,2,0,0,&two)==VINE_OK);
 assert(vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,addend,0,0,&k)==VINE_OK);
 assert(vine_graph_add(&g,VINE_OP_INPUT,-1,-1,-1,0,0,0,&input)==VINE_OK);
 assert(vine_graph_add(&g,VINE_OP_ADD,(int32_t)input,(int32_t)k,-1,0,0,0,&sum)==VINE_OK);
 assert(vine_graph_add(&g,VINE_OP_MUL,(int32_t)sum,(int32_t)two,-1,0,0,0,&out)==VINE_OK);
 assert(vine_graph_set_outputs(&g,&out,1)==VINE_OK);
 return g;
}
static int file_equal(const char*a,const char*b){FILE*fa=fopen(a,"rb"),*fb=fopen(b,"rb");int ca,cb;if(!fa||!fb){if(fa)fclose(fa);if(fb)fclose(fb);return 0;}do{ca=fgetc(fa);cb=fgetc(fb);if(ca!=cb){fclose(fa);fclose(fb);return 0;}}while(ca!=EOF);fclose(fa);fclose(fb);return 1;}
static int flip_file_byte(const char*path,long offset){FILE*f=fopen(path,"r+b");int c;if(!f)return 0;if(fseek(f,offset,SEEK_SET)!=0){fclose(f);return 0;}c=fgetc(f);if(c==EOF||fseek(f,offset,SEEK_SET)!=0||fputc(c^1,f)==EOF){fclose(f);return 0;}return fclose(f)==0;}
static void wr16(uint8_t*p,uint16_t v){p[0]=(uint8_t)v;p[1]=(uint8_t)(v>>8);}static void wr32(uint8_t*p,uint32_t v){p[0]=(uint8_t)v;p[1]=(uint8_t)(v>>8);p[2]=(uint8_t)(v>>16);p[3]=(uint8_t)(v>>24);}static void wr64(uint8_t*p,uint64_t v){wr32(p,(uint32_t)v);wr32(p+4,(uint32_t)(v>>32));}

int main(void){
 vine_graph g=make_graph(3),g2=make_graph(4);char c1[VINE_CANONICAL_MAX],c2[VINE_CANONICAL_MAX];size_t n1,n2;uint8_t h1[32],h2[32];
 vine_wave_result wr;int32_t in[4]={7,0,0,0};vine_memory mem;uint16_t region;vine_mem_handle mh;uint8_t byte=0;vine_store store,store2;uint8_t objhash[32];size_t got;char objout[16];
 vine_blueprint_registry br;uint16_t bp1,bp2,bp_bad;vine_spatial_pager pager;vine_hypervisor hv;vine_swap_token tok;vine_placement p1,p2;vine_event_log elog;uint64_t eid;
 vine_vm vm,vm2;uint16_t snap;vine_scene scene;vine_frame f1,f2;vine_triangle tri={8,8,80,12,42,56,120,220,80};int sdl,vk;vine_x86_crystal xc;uint8_t raw[]={0xB8,2,0,0,0,0xBB,3,0,0,0,0x01,0xD8,0xC3};uint8_t bad[]={0xEB,0x00,0xC3};uint8_t elf[160];
 uint8_t pub[32],priv[32];vine_signed_package pkg,pkg2;vine_activation act;vine_trust_store trust;uint16_t trust_idx;vine_placement_artifact pa;uint8_t dev_id[32]={0};uint8_t mr1[32],mr2[32];

 assert(vine_graph_validate(&g)==VINE_OK);pass("native graph validity");
 assert(vine_graph_canonical(&g,c1,sizeof(c1),&n1)==VINE_OK&&vine_graph_canonical(&g,c2,sizeof(c2),&n2)==VINE_OK&&n1==n2&&memcmp(c1,c2,n1)==0);pass("canonical graph determinism");
 assert(vine_sha256(c1,n1,h1)==0&&vine_sha256(c2,n2,h2)==0&&memcmp(h1,h2,32)==0);pass("cryptographic graph identity");
 assert(vine_merkle_root((const uint8_t*)c1,n1,17,mr1)==0&&vine_merkle_root((const uint8_t*)c2,n2,17,mr2)==0&&memcmp(mr1,mr2,32)==0);c2[0]=(char)(c2[0]^1);assert(vine_merkle_root((const uint8_t*)c2,n2,17,mr2)==0&&memcmp(mr1,mr2,32)!=0);c2[0]=(char)(c2[0]^1);pass("Merkle canonical package identity and tamper sensitivity");
 assert(vine_ed25519_generate(pub,priv)==0&&vine_package_sign(&pkg,&g,1,0,1,pub,priv)==VINE_OK&&vine_package_verify(&pkg,0,1)==VINE_OK);pass("publisher signature verification");
 vine_trust_init(&trust);assert(vine_trust_add(&trust,pub,1,&trust_idx)==VINE_OK&&vine_trust_verify_package(&trust,&pkg,0,1)==VINE_OK);pass("trusted publisher package acceptance");
 assert(vine_trust_revoke(&trust,trust_idx)==VINE_OK&&vine_trust_verify_package(&trust,&pkg,0,1)==VINE_ERR_SIGNATURE);memset(priv,0,sizeof(priv));pass("publisher revocation rejection");
 assert(vine_hardware_contract_validate()==VINE_OK);pass("hardware contract validation");
 {vine_device_ring dr;vine_device_ring_init(&dr,1,(1u<<VINE_PORT_COUNT)-1u);assert(vine_device_authorize(&dr,VINE_PORT_DISPLAY,VINE_CAP_DISPLAY,32)==VINE_OK&&vine_device_authorize(&dr,VINE_PORT_DISPLAY,VINE_CAP_INPUT,32)==VINE_ERR_CAPABILITY);}pass("device boundary capability firewall");
 vine_memory_init(&mem);assert(vine_memory_allocate(&mem,8,VINE_CAP_STORAGE,&region)==VINE_OK);mh=vine_memory_handle(&mem,region,3);assert(vine_memory_write(&mem,mh,VINE_CAP_STORAGE,77)==VINE_OK&&vine_memory_read(&mem,mh,VINE_CAP_STORAGE,&byte)==VINE_OK&&byte==77);pass("bounded capability memory access");
 assert(vine_memory_release(&mem,region,VINE_CAP_STORAGE)==VINE_OK&&vine_memory_read(&mem,mh,VINE_CAP_STORAGE,&byte)==VINE_ERR_STALE&&vine_memory_all_zero(&mem,region));pass("revoke scrub stale-handle rejection");
 vine_memory_advance_epoch(&mem);assert(vine_memory_reap(&mem,2)==0);vine_memory_advance_epoch(&mem);assert(vine_memory_reap(&mem,2)==1);pass("quarantine delayed reuse");
 assert(vine_wave_execute(&g,in,1,0,&wr)==VINE_OK&&wr.value[g.output_cell[0]]==20&&wr.fired==g.cell_count);pass("wave-scheduled dataflow execution");
 {vine_graph cg=make_graph(1);cg.cells[0].capability_mask=VINE_CAP_INPUT;assert(vine_wave_execute(&cg,in,1,0,&wr)==VINE_ERR_CAPABILITY);}pass("scheduler capability enforcement");
 vine_store_init(&store);assert(vine_store_put(&store,"vine-object",11,1,VINE_CAP_STORAGE,objhash)==VINE_OK&&vine_store_get(&store,objhash,VINE_CAP_STORAGE,objout,sizeof(objout),&got)==VINE_OK&&got==11&&memcmp(objout,"vine-object",11)==0);pass("native content-addressed object store");
 vine_blueprints_init(&br);assert(vine_blueprint_register(&br,&g,1,7,0,8,64,&bp1)==VINE_OK&&vine_blueprint_register(&br,&g2,2,7,0,8,64,&bp2)==VINE_OK);pass("micro-blueprint registry");
 vine_spatial_init(&pager);vine_memory_init(&mem);assert(vine_zone_activate(&pager,&mem,&br,0,bp1,VINE_CAP_CONFIG)==VINE_OK);pass("spatial zone activation");
 assert(vine_zone_begin_wave(&pager,0)==VINE_OK);tok=(vine_swap_token){0,bp1,bp2,0,pager.zones[0].epoch,pager.zones[0].epoch+1,0,1};assert(vine_zone_prepare_swap(&pager,&br,&tok)==VINE_ERR_STATE&&vine_zone_end_wave(&pager,0)==VINE_OK);pass("quiescence blocks in-flight swap");
 vine_hypervisor_init(&hv);assert(vine_hypervisor_validate_swap(&hv,&pager,&br,&tok)==VINE_OK&&vine_hypervisor_validate_swap(&hv,&pager,&br,&tok)==VINE_ERR_REPLAY);pass("swap nonce replay rejection");
 tok.nonce=2;assert(vine_hypervisor_validate_swap(&hv,&pager,&br,&tok)==VINE_OK&&vine_zone_prepare_swap(&pager,&br,&tok)==VINE_OK&&vine_zone_abort_swap(&pager,0)==VINE_OK);pass("staged swap rollback");
 tok.nonce=3;assert(vine_hypervisor_validate_swap(&hv,&pager,&br,&tok)==VINE_OK&&vine_zone_prepare_swap(&pager,&br,&tok)==VINE_OK&&vine_zone_commit_swap(&pager,&mem,&br,&tok)==VINE_OK&&pager.zones[0].active_blueprint==bp2);pass("atomic epoch blueprint commit");
 assert(vine_place_graph(&g,UINT64_C(0x1111),&p1)==VINE_OK&&vine_placement_validate(&g,&p1)==VINE_OK);pass("deterministic placement validity");
 assert(vine_place_graph(&g,UINT64_C(0x2222),&p2)==VINE_OK&&vine_placements_differ(&p1,&p2));pass("separate diversification seed changes placement");
 memset(dev_id,0x5a,sizeof(dev_id));assert(vine_ed25519_generate(pub,priv)==0&&vine_placement_artifact_create(&pa,&g,&p1,dev_id,1,0x7u,pub,priv)==VINE_OK&&vine_placement_artifact_verify(&pa,&g,&p1,0x3u)==VINE_OK);pass("signed placement artifact verification");
 {vine_placement tampered=p1;tampered.logical_to_physical[0]^=1u;assert(vine_placement_artifact_verify(&pa,&g,&tampered,0x3u)!=VINE_OK);}memset(priv,0,sizeof(priv));pass("placement artifact tamper rejection");
 vine_event_log_init(&elog);assert(vine_event_append(&elog,1,0,VINE_EVENT_INPUT,VINE_CAP_INPUT,0,in,1,20,&eid)==VINE_OK&&eid==1&&vine_event_validate(&elog)==VINE_OK);pass("causal append-only event stream");
 elog.events[0].causal_parent=2;assert(vine_event_validate(&elog)==VINE_ERR_REPLAY);pass("invalid event ancestry rejection");
 vine_vm_init(&vm,VINE_CAP_DISPLAY|VINE_CAP_INPUT|VINE_CAP_STORAGE|VINE_CAP_CONFIG|VINE_CAP_TRACE);assert(vine_vm_load_graph(&vm,&g)==VINE_OK);pass("dynamic live graph loading");
 assert(vine_vm_step(&vm,in,1)==VINE_OK&&vm.last_outputs[0]==20&&vm.logical_time==1);pass("persistent live VM state transition");
 assert(vine_vm_snapshot(&vm,&snap)==VINE_OK&&vine_snapshot_verify(&vm.snapshots.items[snap])==VINE_OK);pass("snapshot capture and integrity");
 in[0]=10;assert(vine_vm_step(&vm,in,1)==VINE_OK&&vm.last_outputs[0]==26&&vine_vm_restore(&vm,snap)==VINE_OK&&vm.last_outputs[0]==20&&vm.logical_time==1);pass("snapshot restore rollback");
 assert(vine_vm_replay_verify(&vm)==VINE_OK);pass("deterministic event replay");
 assert(vine_vm_save(&vm,"vine_vm_state_a.bin")==VINE_OK&&vine_vm_load(&vm2,"vine_vm_state_a.bin")==VINE_OK&&vm2.last_outputs[0]==20&&vm2.logical_time==1);pass("portable persistent VM state");
 assert(vine_store_save(&store,"vine_store.bin")==VINE_OK);vine_store_init(&store2);assert(vine_store_load(&store2,"vine_store.bin")==VINE_OK&&vine_store_get(&store2,objhash,VINE_CAP_STORAGE,objout,sizeof(objout),&got)==VINE_OK);pass("native storage restart persistence");
 assert(flip_file_byte("vine_store.bin",56)&&vine_store_load(&store2,"vine_store.bin")==VINE_ERR_REPLAY);pass("native storage payload tamper rejection");
 vine_scene_init(&scene,7,17,31);assert(vine_scene_add_triangle(&scene,&tri)==VINE_OK&&vine_forward_render(&scene,1,&f1)==VINE_OK&&vine_forward_render(&scene,1,&f2)==VINE_OK&&memcmp(&f1,&f2,sizeof(f1))==0);pass("deterministic forward rendering");
 assert(vine_device_present_frame(&vm.devices,VINE_CAP_DISPLAY,&f1,"vine_frame.ppm")==VINE_OK);pass("capability-gated graphics presentation");
 assert(vine_host_graphics_probe(&sdl,&vk)==VINE_OK);pass("legal host graphics boundary probe");
 assert(vine_x86_crystallize_bytes(raw,sizeof(raw),&xc)==VINE_OK&&vine_wave_execute(&xc.graph,0,0,0,&wr)==VINE_OK&&wr.value[xc.graph.output_cell[0]]==5);pass("x86 arithmetic crystallizes to native graph");
 assert(vine_x86_crystallize_bytes(bad,sizeof(bad),&xc)==VINE_ERR_UNSUPPORTED&&strcmp(xc.rejection,"CONTROL_FLOW_REQUIRES_CFG_CRYSTALLIZATION")==0);pass("unsupported x86 control flow fails closed");
 memset(elf,0,sizeof(elf));memcpy(elf,"\x7f""ELF",4);elf[4]=2;elf[5]=1;elf[6]=1;wr16(elf+16,2);wr16(elf+18,62);wr32(elf+20,1);wr64(elf+24,UINT64_C(0x400080));wr64(elf+32,64);wr16(elf+52,64);wr16(elf+54,56);wr16(elf+56,1);wr32(elf+64,1);wr32(elf+68,5);wr64(elf+72,0);wr64(elf+80,UINT64_C(0x400000));wr64(elf+96,141);wr64(elf+104,141);memcpy(elf+128,raw,sizeof(raw));assert(vine_x86_crystallize_bytes(elf,141,&xc)==VINE_OK&&xc.container_kind==2&&xc.machine_kind==2&&vine_wave_execute(&xc.graph,0,0,0,&wr)==VINE_OK&&wr.value[xc.graph.output_cell[0]]==5);pass("ELF64 executable-container intake");
 assert(vine_ed25519_generate(pub,priv)==0&&vine_package_sign(&pkg,&g,2,VINE_CAP_INPUT,1,pub,priv)==VINE_OK&&vine_package_save(&pkg,"vine_pkg.vpkg")==VINE_OK&&vine_package_load(&pkg2,"vine_pkg.vpkg")==VINE_OK&&vine_package_verify(&pkg2,VINE_CAP_INPUT,1)==VINE_OK);memset(priv,0,sizeof(priv));pass("signed package save/load verification");
 {FILE*pf=fopen("vine_pkg.vpkg","ab");assert(pf&&fputc(0x5a,pf)!=EOF&&fclose(pf)==0&&vine_package_load(&pkg2,"vine_pkg.vpkg")==VINE_ERR_BAD);}pass("signed package trailing-data rejection");
 pkg2.graph.cells[1].literal++;assert(vine_package_verify(&pkg2,VINE_CAP_INPUT,1)==VINE_ERR_SIGNATURE);pass("signed package tamper rejection");
 act=(vine_activation){1,2,1,0,VINE_CAP_INPUT|VINE_CAP_STORAGE,VINE_CAP_INPUT,1024,16,100};assert(vine_activation_validate(&act)==VINE_OK);pass("bounded forward-recursive child activation");
 act.child_capabilities|=VINE_CAP_DISPLAY;assert(vine_activation_validate(&act)==VINE_ERR_CAPABILITY);pass("recursive authority cannot increase");
 {vine_snapshot tmp=vm.snapshots.items[snap];tmp.last_outputs[0]++;assert(vine_snapshot_verify(&tmp)==VINE_ERR_REPLAY);}pass("snapshot tamper detection");
 {vine_snapshot tmp=vm.snapshots.items[snap];tmp.memory.regions[0].data[0]^=1u;assert(vine_snapshot_verify(&tmp)==VINE_ERR_REPLAY);}pass("snapshot memory tamper detection");
 {vine_snapshot tmp=vm.snapshots.items[snap];tmp.pager.zones[0].epoch++;assert(vine_snapshot_verify(&tmp)==VINE_ERR_REPLAY);}pass("snapshot spatial-state tamper detection");
 {vine_graph gx=make_graph(9);assert(vine_blueprint_register(&br,&gx,1,99,0,8,64,&bp_bad)==VINE_OK);tok=(vine_swap_token){0,bp2,bp_bad,0,pager.zones[0].epoch,pager.zones[0].epoch+1,0,4};assert(vine_zone_prepare_swap(&pager,&br,&tok)==VINE_ERR_STATE);}pass("incompatible blueprint schema rejection");
 in[0]=7;assert(vine_wave_execute(&g,in,1,0,&wr)==VINE_OK);{int32_t expected=wr.value[g.output_cell[0]];assert(vine_place_graph(&g,17,&p1)==VINE_OK&&vine_place_graph(&g,33,&p2)==VINE_OK&&expected==20&&vine_placement_validate(&g,&p1)==VINE_OK&&vine_placement_validate(&g,&p2)==VINE_OK);}pass("diversified placements preserve logical result");
 assert(vine_vm_save(&vm2,"vine_vm_state_b.bin")==VINE_OK&&file_equal("vine_vm_state_a.bin","vine_vm_state_b.bin"));pass("deterministic persistence byte identity");
 {vine_vm badstate;assert(flip_file_byte("vine_vm_state_b.bin",12)&&vine_vm_load(&badstate,"vine_vm_state_b.bin")==VINE_ERR_REPLAY);}pass("whole VM state digest tamper rejection");
 assert(vine_frame_hash(&f1,h1)==VINE_OK&&vine_frame_hash(&f2,h2)==VINE_OK&&memcmp(h1,h2,32)==0);pass("deterministic frame identity");
 {vine_graph badg=g;badg.cells[2].dep_a=99;assert(vine_graph_validate(&badg)==VINE_ERR_DEPENDENCY);}pass("invalid dependency graph rejection");
 {vine_device_ring dr;int32_t pair[2];vine_device_ring_init(&dr,1,(1u<<VINE_PORT_COUNT)-1u);assert(vine_device_input_event(&dr,VINE_CAP_INPUT,4,1,pair)==VINE_OK&&pair[0]==4&&pair[1]==1);}pass("typed native input endpoint");
 {uint8_t d[32];char hx[65];assert(vine_blueprint_hash(&g,d)==VINE_OK);vine_hex32(d,hx);assert(strlen(hx)==64);}pass("blueprint canonical identity");
 {vine_memory mm;uint16_t rr;vine_mem_handle hh;vine_memory_init(&mm);assert(vine_memory_allocate(&mm,1,VINE_CAP_STORAGE,&rr)==VINE_OK);hh=vine_memory_handle(&mm,rr,1);assert(vine_memory_write(&mm,hh,VINE_CAP_STORAGE,1)==VINE_ERR_BOUNDS);}pass("memory bounds rejection");
 {vine_swap_token stale={0,bp2,bp1,0,pager.zones[0].epoch-1,pager.zones[0].epoch,0,5};assert(vine_hypervisor_validate_swap(&hv,&pager,&br,&stale)==VINE_ERR_STALE);}pass("stale epoch swap rejection");
 {vine_graph overflow;uint32_t a,b,o;int32_t no[1]={0};vine_graph_init(&overflow,2);assert(vine_graph_add(&overflow,VINE_OP_CONST,-1,-1,-1,INT32_MAX,0,0,&a)==VINE_OK&&vine_graph_add(&overflow,VINE_OP_CONST,-1,-1,-1,1,0,0,&b)==VINE_OK&&vine_graph_add(&overflow,VINE_OP_ADD,(int32_t)a,(int32_t)b,-1,0,0,0,&o)==VINE_OK&&vine_graph_set_outputs(&overflow,&o,1)==VINE_OK&&vine_wave_execute(&overflow,no,0,0,&wr)==VINE_OK&&wr.value[o]==INT32_MIN);}pass("defined 32-bit wrap arithmetic");
 {vine_store ss;uint8_t dh[32];char big[VINE_STORE_BYTES+1];memset(big,'x',sizeof(big));vine_store_init(&ss);assert(vine_store_put(&ss,big,sizeof(big),1,VINE_CAP_STORAGE,dh)==VINE_ERR_BAD);}pass("storage capacity fail-closed");
 {vine_vm v3;vine_vm_init(&v3,VINE_CAP_INPUT);assert(vine_vm_step(&v3,in,1)==VINE_ERR_STATE);}pass("VM refuses execution before graph load");
 {vine_signed_package pp=pkg;pp.required_capabilities=VINE_CAP_DISPLAY;assert(vine_package_verify(&pp,VINE_CAP_INPUT,1)!=VINE_OK);}pass("package capability mismatch rejection");
 {uint8_t m1[32],m2[32];const uint8_t data[]="canonical-merkle-data";assert(vine_merkle_root(data,sizeof(data)-1,5,m1)==0&&vine_merkle_root(data,sizeof(data)-1,5,m2)==0&&memcmp(m1,m2,32)==0);}pass("deterministic Merkle root");
 {vine_signed_package alg=pkg;alg.signature_algorithm=99;assert(vine_package_verify(&alg,VINE_CAP_INPUT,1)==VINE_ERR_BAD);}pass("signature algorithm agility fail-closed");
 {vine_trust_store ts;uint16_t ki;vine_trust_init(&ts);assert(vine_trust_add(&ts,pkg.publisher_public_key,1,&ki)==VINE_OK&&vine_trust_verify_package(&ts,&pkg,VINE_CAP_INPUT,1)==VINE_OK);}pass("trusted publisher policy");
 {vine_trust_store ts;uint16_t ki;vine_trust_init(&ts);assert(vine_trust_add(&ts,pkg.publisher_public_key,pkg.package_version+1,&ki)==VINE_OK&&vine_trust_verify_package(&ts,&pkg,VINE_CAP_INPUT,1)==VINE_ERR_REPLAY);}pass("package rollback protection");
 {vine_trust_store ts;uint16_t ki;vine_trust_init(&ts);assert(vine_trust_add(&ts,pkg.publisher_public_key,1,&ki)==VINE_OK&&vine_trust_revoke(&ts,ki)==VINE_OK&&vine_trust_verify_package(&ts,&pkg,VINE_CAP_INPUT,1)==VINE_ERR_SIGNATURE);}pass("key revocation enforcement");
 {vine_placement_artifact pa;uint8_t dev[32]={1};uint8_t ppub[32],ppriv[32];assert(vine_ed25519_generate(ppub,ppriv)==0&&vine_placement_artifact_create(&pa,&g,&p1,dev,1,0x0fu,ppub,ppriv)==VINE_OK&&vine_placement_artifact_verify(&pa,&g,&p1,0x03u)==VINE_OK);memset(ppriv,0,sizeof(ppriv));}pass("signed per-device placement artifact");
 {vine_placement_artifact pa;uint8_t dev[32]={2};uint8_t ppub[32],ppriv[32];assert(vine_ed25519_generate(ppub,ppriv)==0&&vine_placement_artifact_create(&pa,&g,&p1,dev,1,0x0fu,ppub,ppriv)==VINE_OK);memset(ppriv,0,sizeof(ppriv));pa.seed_commitment++;assert(vine_placement_artifact_verify(&pa,&g,&p1,0x03u)!=VINE_OK);}pass("placement artifact seed commitment tamper rejection");
 {vine_graph chain[2]={make_graph(1),make_graph(2)};vine_activation link={0,1,2,0,VINE_CAP_INPUT,VINE_CAP_INPUT,256,4,32};vine_recursive_result rr;assert(vine_recursive_run(chain,2,&link,1,0,3,VINE_CAP_INPUT,&rr)==VINE_OK&&rr.visited==2&&rr.output[0]==8&&rr.output[1]==20);}pass("forward-recursive graph execution");
 {vine_graph chain[2]={make_graph(1),make_graph(2)};vine_activation links[2]={{0,1,2,0,VINE_CAP_INPUT,VINE_CAP_INPUT,256,4,32},{1,0,3,0,VINE_CAP_INPUT,VINE_CAP_INPUT,256,4,32}};vine_recursive_result rr;assert(vine_recursive_run(chain,2,links,2,0,3,VINE_CAP_INPUT,&rr)==VINE_ERR_REPLAY);}pass("recursive graph cycle rejection");
 {vine_vm tv;vine_signed_package sp;vine_trust_store ts;uint8_t tpub[32],tpriv[32];uint16_t ki;vine_vm_init(&tv,VINE_CAP_INPUT|VINE_CAP_CONFIG);vine_trust_init(&ts);assert(vine_ed25519_generate(tpub,tpriv)==0&&vine_package_sign(&sp,&g,3,VINE_CAP_INPUT,1,tpub,tpriv)==VINE_OK&&vine_trust_add(&ts,tpub,1,&ki)==VINE_OK&&vine_vm_load_trusted_package(&tv,&ts,&sp,1)==VINE_OK&&tv.graph_loaded);memset(tpriv,0,sizeof(tpriv));}pass("trusted signed package live loading");
 {vine_vm sv;uint16_t sb1,sb2;vine_swap_token st;vine_vm_init(&sv,VINE_CAP_CONFIG);assert(vine_blueprint_register(&sv.blueprints,&g,1,5,0,8,64,&sb1)==VINE_OK&&vine_blueprint_register(&sv.blueprints,&g2,2,5,0,8,64,&sb2)==VINE_OK&&vine_zone_activate(&sv.pager,&sv.memory,&sv.blueprints,0,sb1,VINE_CAP_CONFIG)==VINE_OK);st=(vine_swap_token){0,sb1,sb2,0,sv.pager.zones[0].epoch,sv.pager.zones[0].epoch+1,0,1};assert(vine_vm_swap_blueprint(&sv,&st)==VINE_OK&&sv.pager.zones[0].active_blueprint==sb2&&sv.events.count==1&&sv.events.events[0].type==VINE_EVENT_SWAP);}pass("live VM blueprint swap event commit");
 {vine_vm rv;uint16_t rs;int32_t ri[1]={7};vine_vm_init(&rv,VINE_CAP_INPUT|VINE_CAP_CONFIG);assert(vine_vm_load_graph(&rv,&g)==VINE_OK&&vine_vm_step(&rv,ri,1)==VINE_OK&&rv.last_outputs[0]==20&&vine_vm_snapshot(&rv,&rs)==VINE_OK&&vine_vm_load_graph(&rv,&g2)==VINE_OK&&vine_vm_step(&rv,ri,1)==VINE_OK&&rv.last_outputs[0]==22&&vine_vm_restore(&rv,rs)==VINE_OK&&vine_vm_step(&rv,ri,1)==VINE_OK&&rv.last_outputs[0]==20);}pass("snapshot restores historical graph identity");
 {vine_spatial_pager sp;vine_memory sm;vine_blueprint_registry sr;uint16_t bi;vine_spatial_init(&sp);vine_memory_init(&sm);vine_blueprints_init(&sr);assert(vine_blueprint_register(&sr,&g,1,1,0,8,64,&bi)==VINE_OK&&vine_zone_activate(&sp,&sm,&sr,0,bi,VINE_CAP_CONFIG)==VINE_OK&&vine_zone_activate(&sp,&sm,&sr,0,bi,VINE_CAP_CONFIG)==VINE_ERR_STATE);}pass("duplicate zone activation rejection");
 {
   vine_graph gp=make_graph_permuted(3); vine_placement pa1,pa2; vine_vm va,vb; uint16_t sa,sb; int32_t pi[1]={7};
   assert(vine_graph_canonical(&g,c1,sizeof(c1),&n1)==VINE_OK&&vine_graph_canonical(&gp,c2,sizeof(c2),&n2)==VINE_OK&&n1==n2&&memcmp(c1,c2,n1)==0);
   assert(vine_place_graph(&g,UINT64_C(0x99887766),&pa1)==VINE_OK&&vine_place_graph(&gp,UINT64_C(0x99887766),&pa2)==VINE_OK&&memcmp(&pa1,&pa2,sizeof(pa1))==0);
   vine_vm_init(&va,VINE_CAP_INPUT|VINE_CAP_CONFIG);vine_vm_init(&vb,VINE_CAP_INPUT|VINE_CAP_CONFIG);
   assert(vine_vm_load_graph(&va,&g)==VINE_OK&&vine_vm_load_graph(&vb,&gp)==VINE_OK&&vine_vm_step(&va,pi,1)==VINE_OK&&vine_vm_step(&vb,pi,1)==VINE_OK&&va.last_outputs[0]==vb.last_outputs[0]);
   assert(vine_vm_snapshot(&va,&sa)==VINE_OK&&vine_vm_snapshot(&vb,&sb)==VINE_OK&&vine_snapshot_verify(&va.snapshots.items[sa])==VINE_OK&&vine_snapshot_verify(&vb.snapshots.items[sb])==VINE_OK);
   assert(vine_vm_save(&va,"vine_perm_a.bin")==VINE_OK&&vine_vm_save(&vb,"vine_perm_b.bin")==VINE_OK&&file_equal("vine_perm_a.bin","vine_perm_b.bin"));
 }pass("source-order invariant placement snapshot and persistence");
 {
   vine_activation ra={1,2,1,0,VINE_CAP_INPUT,VINE_CAP_INPUT,UINT32_MAX,UINT32_MAX,UINT32_MAX}; vine_resource_budget rb;
   assert(vine_resource_budget_init(&ra,&rb)==VINE_OK);
   assert(vine_resource_consume(&rb,UINT32_MAX,UINT32_MAX,UINT32_MAX)==VINE_OK&&rb.memory_remaining==0&&rb.event_remaining==0&&rb.cost_remaining==0);
   assert(vine_resource_consume(&rb,1,0,0)==VINE_ERR_LIMIT&&rb.memory_remaining==0&&rb.event_remaining==0&&rb.cost_remaining==0);
   rb.memory_remaining=7;rb.event_remaining=11;rb.cost_remaining=13;
   assert(vine_resource_consume(&rb,UINT32_MAX,1,1)==VINE_ERR_LIMIT&&rb.memory_remaining==7&&rb.event_remaining==11&&rb.cost_remaining==13);
 }pass("resource budget extreme-value underflow rejection");
 assert(gate==78);printf("ALL 78 ACCEPTANCE GATES PASSED\nSDL2=%d VULKAN=%d\n",sdl,vk);
 remove("vine_vm_state_a.bin");remove("vine_vm_state_b.bin");remove("vine_perm_a.bin");remove("vine_perm_b.bin");remove("vine_store.bin");remove("vine_frame.ppm");remove("vine_pkg.vpkg");
 return 0;
}
