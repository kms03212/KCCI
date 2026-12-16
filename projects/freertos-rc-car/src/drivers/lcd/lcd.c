#include "lcd.h"

#define LCD_RS  0
#define LCD_RW  1
#define LCD_E   2
#define LCD_BL  3

static I2C_HandleTypeDef *lcd_hi2c1;
static uint8_t lcdData;

static void Lcd_sendData(uint8_t data)
{
  HAL_I2C_Master_Transmit(lcd_hi2c1, 0x27 << 1, &data, 1, 100);
}

static void Lcd_cmdMode(void)
{
  lcdData &= ~(1 << LCD_RS);
}

static void Lcd_dataMode(void)
{
  lcdData |= (1 << LCD_RS);
}

static void Lcd_writeMode(void)
{
  lcdData &= ~(1 << LCD_RW);
}

static void Lcd_enHigh(void)
{
  lcdData |= (1 << LCD_E);
  Lcd_sendData(lcdData);
}

static void Lcd_enLow(void)
{
  lcdData &= ~(1 << LCD_E);
  Lcd_sendData(lcdData);
}

void Lcd_backlightOn(void)
{
  lcdData |= (1 << LCD_BL);
  Lcd_sendData(lcdData);
}

void Lcd_backlightOff(void)
{
  lcdData &= ~(1 << LCD_BL);
  Lcd_sendData(lcdData);
}

static void Lcd_writeNibble(uint8_t data)
{
  Lcd_enHigh();
  lcdData = (lcdData & 0x0f) | (data & 0xf0);
  Lcd_sendData(lcdData);
  Lcd_enLow();
}

static void Lcd_writeByte(uint8_t data)
{
  Lcd_writeNibble(data);
  data <<= 4;
  Lcd_writeNibble(data);
}

void Lcd_writeCmdData(uint8_t data)
{
  Lcd_cmdMode();
  Lcd_writeMode();
  Lcd_writeByte(data);
}

void Lcd_writeCharData(uint8_t data)
{
  Lcd_dataMode();
  Lcd_writeMode();
  Lcd_writeByte(data);
}

void Lcd_init(I2C_HandleTypeDef *hi2c)
{
  lcd_hi2c1 = hi2c;
  HAL_Delay(40);
  Lcd_cmdMode();
  Lcd_writeMode();
  Lcd_writeNibble(0x30);
  HAL_Delay(5);
  Lcd_writeNibble(0x30);
  HAL_Delay(1);
  Lcd_writeNibble(0x30);

  Lcd_writeNibble(0x20);
  Lcd_writeByte(0x28);
  Lcd_writeByte(0x08);
  Lcd_writeByte(0x01);
  Lcd_writeByte(0x06);
  Lcd_writeByte(0x0c);
  Lcd_backlightOn();
}

void Lcd_writeString(char *str)
{
  int i;

  for (i = 0; str[i]; i++) {
    Lcd_writeCharData(str[i]);
  }
}

void Lcd_gotoXY(uint8_t row, uint8_t col)
{
  uint8_t lcdRegAddr;
  uint8_t cmd;

  col %= 16;
  row %= 2;
  lcdRegAddr = (0x40 * row) + col;
  cmd = 0x80 + lcdRegAddr;
  Lcd_writeCmdData(cmd);
}

void Lcd_writeStringXY(uint8_t row, uint8_t col, char *str)
{
  Lcd_gotoXY(row, col);
  Lcd_writeString(str);
}

