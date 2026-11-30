# StorageFormatsExample

O mesmo **dataset** (uma tabela de registros em memória, o `TDataSet` do Delphi e do Lazarus) gravado e lido de volta em JSON, BIN, CSV, BSON e XML, com o tamanho de cada um lado a lado. Um *storage* é o formato em que um dataset viaja ou fica guardado (no DBWare, em arquivo ou onde você precisar); escolher entre eles é questão de tamanho, de quem vai ler os bytes e de o formato guardar ou não os tipos exatos. Não há servidor nem banco: o dataset vive na memória (uma memtable, dataset só de memória: a do FireDAC no Delphi, o `TBufDataset` no Lazarus). O DBWare é a parte do RAL que leva datasets e SQL pela rede; este exemplo usa só os formatos dele.

## Passo a passo

1. Pegue a classe do link do formato com `TRALStorageLink.GetStorageClass(rsfJSON)` (ou `rsfBIN`, `rsfCSV`, `rsfBSON`, `rsfXML`): cada unit de storage registra a sua, e o formato cujo pacote não está ligado volta `nil`.
2. Grave o dataset com `Link.SaveToStream(Dataset)`: são os mesmos bytes que o DBWare manda pela rede.
3. Leia-os de volta num dataset vazio com `Link.LoadFromStream(Dataset, Stream)`: os campos nascem junto com os dados.

No Lazarus, o `TBufDataset` puro não abre sem `CreateDataset`, e o storage só lhe dá as definições dos campos; por isso o exemplo traz o `TMemDataSet`, uma subclasse de oito linhas que faz o `CreateDataset` sozinha (é o que os memtables do RAL já fazem).

## Como rodar

Pacotes: `PascalRAL`, `RALStoragePackage`, `RALStorageBSONPackage` e `RALModuleXMLPackage` (no Lazarus, os mesmos nomes). Compile e execute.

## O que aparece na tela

```
Dataset: 200 records, 5 fields
JSON    11525 bytes, back: 200 records, first "Product 1"
BIN      8182 bytes, back: 200 records, first "Product 1"
CSV     11030 bytes, back: 200 records, first "Product 1"
BSON    12414 bytes, back: 200 records, first "Product 1"
XML     18964 bytes, back: 200 records, first "Product 1"
```

(Saída do Lazarus no Linux; no Delphi os tamanhos mudam, porque a memtable e o formato dos campos são outros.)

## Depois

Guia: [Storage XML](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/storage-xml) e [Banco de dados (DBWare)](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware). Para o XML em si, o [XMLExample](../XMLExample).
