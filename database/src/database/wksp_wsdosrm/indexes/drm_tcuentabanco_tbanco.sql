create index wksp_wsdosrm.drm_tcuentabanco_tbanco on
    wksp_wsdosrm.drm_tcuentabanco (
        cuentabanco_tbanco
    );


-- sqlcl_snapshot {"hash":"03ca7af15fc56814601138bfa76d72cbd373e254","type":"INDEX","name":"DRM_TCUENTABANCO_TBANCO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TCUENTABANCO_TBANCO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TCUENTABANCO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>CUENTABANCO_TBANCO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}