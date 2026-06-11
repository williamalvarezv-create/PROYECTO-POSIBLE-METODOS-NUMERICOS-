#include <dht.h>

dht DHT;
#define DHT11_PIN 8

void setup() {
  Serial.begin(9600);
}

void loop() {
  int chk = DHT.read11(DHT11_PIN);

  if (chk == 0) {
    // Enviamos Temperatura, un espacio y Humedad (es el formato ideal)
    Serial.print(DHT.temperature);
    Serial.print(" ");             
    Serial.println(DHT.humidity);  
  }

  delay(2000); 
}