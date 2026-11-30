#include "x86_crystallizer.h"
#include "../07_WAVE_SCHEDULER/wave_scheduler.h"
#include <stdio.h>
int main(int argc,char**argv){vine_x86_crystal c;vine_wave_result r;int32_t inputs[8]={0};int rc;if(argc!=2){fprintf(stderr,"usage: vine-x86 FILE\n");return 2;}rc=vine_x86_crystallize_file(argv[1],&c);if(rc!=VINE_OK){fprintf(stderr,"REJECT: %s (%d)\n",c.rejection,rc);return 1;}rc=vine_wave_execute(&c.graph,inputs,8,0,&r);if(rc!=VINE_OK){fprintf(stderr,"EXEC_REJECT: %d\n",rc);return 1;}printf("VINE_X86_ACCEPT container=%u machine=%u decoded=%u result=%d\n",c.container_kind,c.machine_kind,c.decoded_instructions,r.value[c.graph.output_cell[0]]);return 0;}
