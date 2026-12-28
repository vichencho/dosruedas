create index wksp_wsdosrm.dmm_tordendetalle_tproducto on
    wksp_wsdosrm.dmm_tordendetalle (
        ordendetalle_tproducto
    );


-- sqlcl_snapshot {"hash":"607cb8416293dbe2a5b6ed33187be447aa65c69b","type":"INDEX","name":"DMM_TORDENDETALLE_TPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDENDETALLE_TPRODUCTO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TPRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}