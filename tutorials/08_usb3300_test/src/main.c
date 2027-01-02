// Direct HS MSC, SCSI transparent, Bulk-Only Transport, LUN 0.
#include <stdint.h>
#include <string.h>
#include "xil_printf.h"
#include "usb_hw.h"
#include "usb_defs.h"
#include "timer.h"
#include "host_addr.h"
#include "diskio.h"

typedef uint8_t ubyte;
typedef struct { unsigned ep, toggle, ping; } Pipe;
static Pipe bin, bout;
static unsigned address, last_lba, tag;
static int mounted;
static FATFS fs;
static DIR dir;
static FILINFO info;
static ubyte config[1024];

static unsigned le16(const ubyte *p) { return p[0] | p[1]<<8; }
static unsigned be32(const ubyte *p) {
    return (unsigned)p[0]<<24 | p[1]<<16 | p[2]<<8 | p[3];
}
// A NAK does not advance the toggle. Abort on protocol errors.
static int packet(Pipe *p, unsigned token, ubyte *buf, int len) {
    unsigned long start = timer_now();
    do {
        ubyte pid = p->toggle ? PID_DATA1 : PID_DATA0, resp=0;
        int n;
        if (token==PID_IN) {
            n=usbhw_transfer_in(token,address,p->ep,&resp,buf,len);
            if (n>=0 && resp!=pid) return -1;
        } else {
            // Bulk OUT NYET accepted the previous packet. PING before the next OUT.
            if (p->ping) {
                n=usbhw_transfer_in(PID_PING,address,p->ep,&resp,NULL,0);
                if (n==USB_RES_NAK) continue;
                if (n!=0 || resp!=PID_ACK) return -1;
                p->ping=0;
            }
            n=usbhw_transfer_out(token,address,p->ep,1,pid,buf,len);
            if (token==PID_OUT && p->ep && (n==USB_RES_NYET || n==USB_RES_NAK)) {
                p->ping=1;
                if (n==USB_RES_NYET) n=USB_RES_OK;
            }
            if (!n) n=len;
        }
        if (n>=0) { p->toggle^=1; return n; }
        if (n!=USB_RES_NAK) return -1;
    } while (timer_now()-start < 3000);
    return -1;
}

static int control(unsigned request, unsigned value, ubyte *data, unsigned len) {
    Pipe ep={0};
    ubyte setup[]={len?0x80:0,request,value,value>>8,0,0,len,len>>8};
    if (packet(&ep,PID_SETUP,setup,8)!=8) return -1;
    unsigned taken=0;
    while (taken<len) {
        unsigned size=len-taken>64 ? 64 : len-taken;
        int n=packet(&ep,PID_IN,data+taken,size);
        if (n<0) return -1;
        taken+=n;
        if (n<64) break;
    }
    ep.toggle=1;
    if (packet(&ep,len?PID_OUT:PID_IN,NULL,0)!=0) return -1;
    return taken==len ? 0 : -1;
}

static int enumerate(void) {
    ubyte dev[18];
    if (control(6,0x100,dev,18) || dev[1]!=1 || dev[7]!=64) return -1;
    xil_printf("VID=%04x PID=%04x\r\n",le16(dev+8),le16(dev+10));
    if (control(5,1,NULL,0)) return -1;
    timer_sleep(3);
    address=1;
    if (control(6,0x200,config,9) || config[1]!=2) return -1;
    unsigned total=le16(config+2);
    if (total<9 || total>sizeof config || control(6,0x200,config,total)) return -1;
    int msc=0;
    for (unsigned i=0;i+2<=total;) {
        ubyte *d=config+i;
        if (d[0]<2 || i+d[0]>total) return -1;
        if (d[1]==4) {
            if (msc) break;
            msc=d[0]>=9 && d[3]==0 && d[5]==8 && d[6]==6 && d[7]==0x50;
        } else if (msc && d[1]==5 && d[0]>=7 && (d[3]&3)==2 && le16(d+4)==512) {
            Pipe *p=(d[2]&128)?&bin:&bout;
            p->ep=d[2]&15;
        }
        i+=d[0];
    }
    if (!bin.ep || !bout.ep || !config[5]) return -1;
    return control(9,config[5],NULL,0);
}

// All implemented SCSI operations are read-only. Validate CSW even on CHECK CONDITION.
static int scsi(ubyte opcode,unsigned lba,ubyte *dst,unsigned length) {
    ubyte cbw[31]={'U','S','B','C'}, csw[13];
    ++tag;
    memcpy(cbw+4,&tag,4);
    memcpy(cbw+8,&length,4);
    cbw[12]=0x80;
    cbw[14]=opcode<0x20 ? 6 : 10;
    cbw[15]=opcode;
    if (opcode==0x28) {
        for(int i=0;i<4;i++) cbw[17+i]=lba>>(24-i*8);
        cbw[23]=1;
    } else if (opcode==3 || opcode==0x12) cbw[19]=length;
    if (packet(&bout,PID_OUT,cbw,31)!=31) return -1;
    int n=length ? packet(&bin,PID_IN,dst,length) : 0;
    if (n<0 || packet(&bin,PID_IN,csw,13)!=13 ||
        memcmp(csw,"USBS",4) || memcmp(csw+4,&tag,4)) return -1;
    if (csw[12]==1) return 1;
    if (csw[12] || memcmp(csw+8,"\0\0\0\0",4) || n!=(int)length) return -1;
    return 0;
}

static int probe(void) {
    ubyte buf[36];
    if (scsi(0x12,0,buf,36)) return -1;
    for(int i=0;i<30;i++) {
        int r=scsi(0,0,NULL,0);
        if (!r) {
            if (scsi(0x25,0,buf,8) || be32(buf+4)!=512) return -1;
            last_lba=be32(buf);
            if(last_lba==UINT32_MAX) return -1;
            mounted=1;
            return 0;
        }
        if (r<0 || scsi(3,0,buf,18)) break;
        timer_sleep(100);
    }
    return -1;
}
DSTATUS disk_status(BYTE d) { return d || !mounted ? STA_NOINIT : 0; }
DSTATUS disk_initialize(BYTE d) { return disk_status(d); }
DRESULT disk_read(BYTE d,BYTE *buf,LBA_t sector,UINT count) {
    if (disk_status(d)) return RES_NOTRDY;
    if (!count || sector>last_lba || count-1>last_lba-sector) return RES_PARERR;
    while(count--) {
        if (scsi(0x28,sector++,buf,512)) { mounted=0; return RES_ERROR; }
        buf+=512;
    }
    return RES_OK;
}
DRESULT disk_ioctl(BYTE d,BYTE cmd,void *p) {
    if (disk_status(d)) return RES_NOTRDY;
    switch(cmd) {
    case CTRL_SYNC: break;
    case GET_SECTOR_SIZE: *(WORD*)p=512; break;
    case GET_SECTOR_COUNT: *(LBA_t*)p=last_lba+1; break;
    default: return RES_PARERR;
    }
    return RES_OK;
}
int main(void) {
    xil_printf("\r\nH4 USB HS: waiting for device\r\n");
    usbhw_init(HOST_BASE);
    if (usbhw_reset()) { xil_printf("HS negotiation failed\r\n"); return 1; }
    if (enumerate()) { xil_printf("HS enumeration failed\r\n"); return 2; }
    xil_printf("HS MSC, bulk MPS 512\r\n");
    if (probe()) { xil_printf("SCSI probe failed\r\n"); return 3; }
    FRESULT r=f_mount(&fs,"0:",1);
    if (!r) r=f_opendir(&dir,"0:/");
    if (!r) {
        while (!(r=f_readdir(&dir,&info)) && info.fname[0])
            xil_printf("%s %u %s\r\n",(info.fattrib&AM_DIR)?"DIR ":"FILE",(unsigned)info.fsize,info.fname);
        f_closedir(&dir);
    }
    xil_printf("FatFs result %d\r\n",r);
    return r;
}
