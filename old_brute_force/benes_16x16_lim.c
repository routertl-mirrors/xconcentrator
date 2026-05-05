//Software for finding possible word routing in the 16x16 Benes network
//We are simulating the 16x16 Benes network (prepared e.g. for 32-bit to PCIe4 512-bit data concentration)
//Based on a similar tool from https://gitlab.com/WZabISE/concentrator
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

typedef uint8_t t_data;

inline void swap(t_data * i1, t_data * i2,
                 t_data * o1, t_data * o2, uint32_t sw)
{
    if(sw) {
        *o1 = *i2;
        *o2 = *i1;
    } else {
        *o1 = *i1;
        *o2 = *i2;
    }
}

int main(int argc, char * argv[]) {
    uint64_t isw = 0;
    FILE * fout=fopen(argv[1],"wt");
    for (isw = 0; isw < (1ll<<32); isw++) {
        //Define the layers
        t_data l0[16],l1[16],l2[16],l3[16], l4[16];
        //Initialize them to "unknown" value: 100
        for(int i=0; i<16; i++)
            l0[8]=l1[i]=l2[i]=l3[i]=l4[i]=100;
        for(int i=0; i<16; i++) l0[i]=i;
        //1st layer of switches
        swap(&l0[0],&l0[1],&l1[0],&l1[8],isw & (1<<0));
        swap(&l0[2],&l0[3],&l1[1],&l1[9],isw & (1<<1));
        swap(&l0[4],&l0[5],&l1[2],&l1[10],isw & (1<<2));
        swap(&l0[6],&l0[7],&l1[3],&l1[11],isw & (1<<3));
        swap(&l0[8],&l0[9],&l1[4],&l1[12],isw & (1<<4));
        swap(&l0[10],&l0[11],&l1[5],&l1[13],isw & (1<<5));
        swap(&l0[12],&l0[13],&l1[6],&l1[14],isw & (1<<6));
        swap(&l0[14],&l0[15],&l1[7],&l1[15],isw & (1<<7));
        //2nd layer of switches
        swap(&l1[0],&l1[1],&l2[0],&l2[4],isw & (1<<8));
        swap(&l1[2],&l1[3],&l2[1],&l2[5],isw & (1<<9));
        swap(&l1[4],&l1[5],&l2[2],&l2[6],isw & (1<<10));
        swap(&l1[6],&l1[7],&l2[3],&l2[7],isw & (1<<11));
        swap(&l1[8],&l1[9],&l2[8],&l2[12],isw & (1<<12));
        swap(&l1[10],&l1[11],&l2[9],&l2[13],isw & (1<<13));
        swap(&l1[12],&l1[13],&l2[10],&l2[14],isw & (1<<14));
        swap(&l1[14],&l1[15],&l2[11],&l2[15],isw & (1<<15));
        //3rd layer of switches
        swap(&l2[0],&l2[1],&l3[0],&l3[2],isw & (1<<16));
        swap(&l2[2],&l2[3],&l3[1],&l3[3],isw & (1<<17));
        swap(&l2[4],&l2[5],&l3[4],&l3[6],isw & (1<<18));
        swap(&l2[6],&l2[7],&l3[5],&l3[7],isw & (1<<19));
        swap(&l2[8],&l2[9],&l3[8],&l3[10],isw & (1<<20));
        swap(&l2[10],&l2[11],&l3[9],&l3[11],isw & (1<<21));
        swap(&l2[12],&l2[13],&l3[12],&l3[14],isw & (1<<22));
        swap(&l2[14],&l2[15],&l3[13],&l3[15],isw & (1<<23));
        //4th layer of switches 
        swap(&l3[0],&l3[1],&l4[0],&l4[8],isw & (1<<24));
        swap(&l3[2],&l3[3],&l4[4],&l4[12],isw & (1<<25));
        swap(&l3[4],&l3[5],&l4[2],&l4[10],isw & (1<<26));
        swap(&l3[6],&l3[7],&l4[6],&l4[14],isw & (1<<27));
        swap(&l3[8],&l3[9],&l4[1],&l4[9],isw & (1<<28));
        swap(&l3[10],&l3[11],&l4[5],&l4[13],isw & (1<<29));
        swap(&l3[12],&l3[13],&l4[3],&l4[11],isw & (1<<30));
        swap(&l3[14],&l3[15],&l4[7],&l4[15],isw & (1<<31));

        //Print the value of the word and the produces permutation.  
        fprintf(fout,"%8.8x:%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x\n",isw,
                (int)l4[0],(int)l4[1],(int)l4[2],(int)l4[3],
                (int)l4[4],(int)l4[5],(int)l4[6],(int)l4[7],
                (int)l4[8],(int)l4[9],(int)l4[10],(int)l4[11],
                (int)l4[12],(int)l4[13],(int)l4[14],(int)l4[15]
                );
    }
    fclose(fout);
    return 0;
}
