create index wksp_wsdosrm.hao_tordendetalle_tproducto on
    wksp_wsdosrm.hao_tordendetalle (
        ordendetalle_tproducto
    );


-- sqlcl_snapshot {"hash":"d28a39f3f452e9b6977492ba8d248cfae3ef0b0b","type":"INDEX","name":"HAO_TORDENDETALLE_TPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDENDETALLE_TPRODUCTO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TPRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}