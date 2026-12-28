create index wksp_wsdosrm.dmm_tordendetalle_torden on
    wksp_wsdosrm.dmm_tordendetalle (
        ordendetalle_torden
    );


-- sqlcl_snapshot {"hash":"d108c66385c6601f65630bbd0434c09996df9b43","type":"INDEX","name":"DMM_TORDENDETALLE_TORDEN","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDENDETALLE_TORDEN</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDENDETALLE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENDETALLE_TORDEN</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}